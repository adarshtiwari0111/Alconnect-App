import 'package:alconnect/models/user/user_model.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/utils/network_errors.dart';
import 'package:alconnect/services/ChatDatabase.dart';
import 'package:dio/dio.dart' hide Response;
import 'package:alconnect/features/events/presentation/pages/discover_events_screen.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_screen.dart';
import 'package:alconnect/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:alconnect/features/posts/presentation/pages/dashboard_screen.dart';
import 'package:alconnect/features/posts/presentation/pages/new_post_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../posts/presentation/controllers/post_controller.dart';

enum UserSyncSource { bootstrap, drawer, login, profileUpdate }

/// Handles bottom-navigation state, authenticated user state,
/// notification setup, and logout flow.
class NavigationController extends GetxController {
  // ==============================
  // Navigation
  // ==============================

  final selectedIndex = 0.obs;

  final screens = [
    () => const DashboardScreen(),
    () => const ExploreScreen(),
    () => const NewPostScreen(),
    () => const NotificationsScreen(),
    () => const DiscoverEventsScreen(),
  ];

  final currentUser = Rxn<UserApp>();
  final isLoadingUser = false.obs;
  final isDrawerProfileLoading = false.obs;
  final isVisible = true.obs;
  final lastErrorMessage = RxnString();

  final IAuthService _authServices;
  final INotificationService _notificationService;

  Future<void>? _userSyncInFlight;
  DateTime? _lastUserSyncAt;
  static const _userSyncTtl = Duration(minutes: 5);

  NavigationController({
    required IAuthService authServices,
    required INotificationService notificationService,
  })  : _authServices = authServices,
        _notificationService = notificationService;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    try {
      await _notificationService.initialize();
    } catch (_) {
      // Non-fatal: app should continue even if notification setup fails.
    }
  }

  // ==============================
  // USER
  // ==============================

  /// True when drawer can show name/avatar (not placeholder "U").
  bool get isDrawerProfileReady {
    final user = currentUser.value;
    if (user == null) return false;
    return user.id.trim().isNotEmpty && user.name.trim().isNotEmpty;
  }

  Future<void> loadCachedUserIfNeeded() => _restoreCachedUserIfNeeded();

  /// Sets user immediately after login and marks sync as fresh.
  Future<void> applyUserFromLogin(UserApp user) async {
    final resolved = _resolveDisplayUser(user);
    currentUser.value = resolved;
    _lastUserSyncAt = DateTime.now();
    try {
      await ChatDatabase().saveUser(resolved.toJson(), resolved.id);
    } catch (_) {}
  }

  UserApp _resolveDisplayUser(UserApp user) {
    if (user.name.trim().isNotEmpty) return user;

    final firebaseName =
        FirebaseAuth.instance.currentUser?.displayName?.trim();
    if (firebaseName != null && firebaseName.isNotEmpty) {
      return user.copyWith(name: firebaseName);
    }

    final email = user.email.trim();
    if (email.isNotEmpty && email.contains('@')) {
      return user.copyWith(name: email.split('@').first);
    }

    return user;
  }

  /// Updates in-memory user and persists to local cache.
  Future<void> applyUserPatch(UserApp user) async {
    currentUser.value = user;
    _lastUserSyncAt = DateTime.now();
    try {
      await ChatDatabase().saveUser(user.toJson(), user.id);
    } catch (_) {}
  }

  bool shouldRefreshUser(UserSyncSource source) {
    if (currentUser.value == null) return true;
    if (_lastUserSyncAt == null) return true;
    if (source == UserSyncSource.bootstrap) {
      return DateTime.now().difference(_lastUserSyncAt!) > _userSyncTtl;
    }
    return true;
  }

  Future<void> syncCurrentUser({
    required UserSyncSource source,
    bool force = false,
    bool silent = false,
  }) async {
    if (_userSyncInFlight != null) {
      return _userSyncInFlight;
    }

    if (!force && !shouldRefreshUser(source)) {
      return;
    }

    _userSyncInFlight = _fetchAndPersistUser(silent: silent)
        .whenComplete(() => _userSyncInFlight = null);

    return _userSyncInFlight;
  }

  /// Fresh profile fetch for the navigation drawer.
  Future<void> refreshDrawerProfile() async {
    if (currentUser.value == null) {
      await loadCachedUserIfNeeded();
    }

    final hadUser = currentUser.value != null;
    if (!hadUser) {
      isDrawerProfileLoading.value = true;
    }

    try {
      await syncCurrentUser(
        source: UserSyncSource.drawer,
        force: !isDrawerProfileReady,
        silent: hadUser,
      );
      if (!isDrawerProfileReady) {
        _reportError('Could not refresh profile.', silent: false);
      }
    } finally {
      isDrawerProfileLoading.value = false;
    }
  }

  Future<void> getUser() => syncCurrentUser(
        source: UserSyncSource.profileUpdate,
        force: true,
      );

  Future<void> _fetchAndPersistUser({required bool silent}) async {
    try {
      isLoadingUser.value = true;

      final response = await _authServices.getUserDetails();

      if (response.statusCode == 200 && response.data?['data'] != null) {
        currentUser.value = UserApp.fromJson(response.data?['data']);
        _lastUserSyncAt = DateTime.now();

        final userJson = response.data?['data'] as Map<String, dynamic>?;
        if (userJson != null) {
          final userId = currentUser.value?.id ?? '';
          if (userId.isNotEmpty) {
            await ChatDatabase().saveUser(userJson, userId);
          }
        }
      } else if (isAuthHttpStatus(response.statusCode)) {
        await logout();
        _reportError('Failed to load user data', silent: silent);
      } else {
        await _restoreCachedUserIfNeeded();
        _reportError(
          'Could not refresh profile. Showing saved data.',
          silent: silent,
        );
      }
    } catch (e) {
      if (isNetworkError(e)) {
        await _restoreCachedUserIfNeeded();
        _reportError('You are offline. Showing saved profile.', silent: silent);
        return;
      }
      if (isAuthHttpStatus((e is DioException) ? e.response?.statusCode : null)) {
        await logout();
        _reportError('Session expired. Please log in again.', silent: silent);
        return;
      }
      await _restoreCachedUserIfNeeded();
      _reportError(
        'Could not refresh profile. Showing saved data.',
        silent: silent,
      );
    } finally {
      isLoadingUser.value = false;
    }
  }

  Future<void> _restoreCachedUserIfNeeded() async {
    if (currentUser.value != null) return;
    final cached = await ChatDatabase().loadUser();
    if (cached != null) {
      currentUser.value = UserApp.fromJson(cached);
    }
  }

  // ==============================
  // LOGOUT
  // ==============================

  Future<void> logout() async {
    try {
      await _authServices.logout();

      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }

      await FirebaseAuth.instance.signOut();

      if (Get.isRegistered<PostController>()) {
        Get.find<PostController>().clearPostsState();
      }

      currentUser.value = null;
      isVisible.value = true;
      _userSyncInFlight = null;
      _lastUserSyncAt = null;

      ChatDatabase().clearAllData().catchError((_) {});

      if (Get.isRegistered<ApiService>()) {
        Get.find<ApiService>().clearCache();
      }

      Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      _showError('Logout failed');
    }
  }

  // ==============================
  // Helper
  // ==============================

  void _reportError(String message, {required bool silent}) {
    if (!silent || currentUser.value == null) {
      _showError(message);
    }
  }

  void _showError(String message) {
    lastErrorMessage.value = message;
  }
}

