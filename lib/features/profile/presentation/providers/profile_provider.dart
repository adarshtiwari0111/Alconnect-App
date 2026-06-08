import 'dart:collection';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/core/utils/app_snackbar.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/connections/data/services/connection_services.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:alconnect/models/connection/connection_models.dart' as network;
import 'package:alconnect/models/post/post_model.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:alconnect/features/auth/presentation/utils/profile_image_crop.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Enum representing the connection status between the viewing user and the profile user.
enum ConnectionStatus {
  /// The profile displayed is the current user's own profile.
  self,

  /// No connection exists.
  none,

  /// Connection is accepted/established.
  accepted,

  /// Connection request was sent by the viewing user (pending response).
  pendingSent,

  /// Connection request was received from the profile user (awaiting response).
  pendingReceived,
}

/// Manages UI state for the profile screen including photo updates, posts loading,
/// and connection requests.
///
/// This provider is responsible for:
/// - Loading and managing user profile data
/// - Handling profile photo uploads and removals
/// - Fetching user posts
/// - Managing connection request state
/// - Syncing state with global navigation controller
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required UserApp? user,
    required ImagePicker imagePicker,
    required GlobalUploadService uploadService,
    required ConnectionServices connectionServices,
    required PostController postController,
    required AuthServices authServices,
    required NavigationController navigationController,
  })  : _currentUser = user,
        _imagePicker = imagePicker,
        _uploadService = uploadService,
        _connectionServices = connectionServices,
        _postController = postController,
        _authServices = authServices,
        _navigationController = navigationController {
    _photoUrl = user?.photoURL ?? 'Nill';
    _coverUrl = user?.coverImageUrl ?? '';
    _connectionStatus =
        isOwnProfile ? ConnectionStatus.self : ConnectionStatus.none;
  }

  UserApp? _currentUser;
  final ImagePicker _imagePicker;
  final GlobalUploadService _uploadService;
  final ConnectionServices _connectionServices;
  final PostController _postController;
  final AuthServices _authServices;
  final NavigationController _navigationController;

  bool _isUpdatingPhoto = false;
  bool _isUpdatingCover = false;
  bool _isLoadingNetwork = false;
  bool _isSendingRequest = false;
  bool _isWithdrawingRequest = false;
  bool _isDisconnecting = false;
  bool _isLoadingOtherProfile = false;
  late String _photoUrl;
  late String _coverUrl;
  List<PostModel> _selfPosts = [];
  List<ConnectionUserModel> _followers = [];
  ConnectionStatus _connectionStatus = ConnectionStatus.self;
  int _connectionsCount = 0;
  final int _followingCount = 0;
  int _followersCount = 0;
  int _likesCount = 0;

  UserApp? get currentUser => _currentUser;
  NavigationController get navigationController => _navigationController;
  bool get isUpdatingPhoto => _isUpdatingPhoto;
  bool get isUpdatingCover => _isUpdatingCover;
  bool get isLoadingNetwork => _isLoadingNetwork;
  bool get isSendingRequest => _isSendingRequest;
  bool get isWithdrawingRequest => _isWithdrawingRequest;
  bool get isDisconnecting => _isDisconnecting;
  bool get isConnected =>
      !isOwnProfile && _connectionStatus == ConnectionStatus.accepted;
  bool get isPendingSent =>
      !isOwnProfile && _connectionStatus == ConnectionStatus.pendingSent;
  bool get isLoadingOtherProfile => _isLoadingOtherProfile;
  String get photoUrl => _photoUrl;
  String get coverUrl => _coverUrl;
  UnmodifiableListView<PostModel> get selfPosts =>
      UnmodifiableListView(_selfPosts);
  UnmodifiableListView<ConnectionUserModel> get followers =>
      UnmodifiableListView(_followers);
  UnmodifiableListView<ConnectionUserModel> get connections => followers;
  ConnectionStatus get connectionStatus => _connectionStatus;
  int get connectionsCount => _connectionsCount;
  int get followingCount => _followingCount;
  int get followersCount => _followersCount;
  int get likesCount => _likesCount;

  bool get isOwnProfile {
    final viewer = _navigationController.currentUser.value;
    return viewer?.id.isNotEmpty == true && viewer?.id == _currentUser?.id;
  }

  /// Initializes the provider by setting connection status and loading user posts.
  void applyUser(UserApp user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> initialize() async {
    _connectionStatus =
        isOwnProfile ? ConnectionStatus.self : ConnectionStatus.none;
    notifyListeners();

    if (isOwnProfile) {
      await _refreshOwnProfileFromServer();
    } else {
      await loadOtherUserProfile();
    }

    await Future.wait([
      loadSelfPosts(),
      loadConnections(),
    ]);
  }

  Future<void> _refreshOwnProfileFromServer() async {
    try {
      await _navigationController.getUser();
      final refreshed = _navigationController.currentUser.value;
      if (refreshed != null) {
        _currentUser = refreshed;
        _syncMediaUrlsFromUser();
        notifyListeners();
      }
    } catch (e, stackTrace) {
      debugPrint('Error refreshing own profile: $e\n$stackTrace');
    }
  }

  /// Fetches full profile details and connection state for another user.
  Future<void> loadOtherUserProfile() async {
    if (isOwnProfile) return;

    if (Get.isRegistered<ConnectionController>()) {
      final connectionController = Get.find<ConnectionController>();
      await connectionController.ensureRequestsLoaded();
      await connectionController.fetchConnections(forceRefresh: true);
    }

    final userId = _resolveProfileUserId(_currentUser?.id.trim() ?? '');
    if (userId.isEmpty) return;

    if (_currentUser != null && _currentUser!.id.trim() != userId) {
      _currentUser = _currentUser!.copyWith(id: userId);
    }

    final seedUser = _currentUser;
    _connectionsCount = 0;

    // Prevent stale cover/photo from a previously opened profile.
    _photoUrl = 'Nill';
    _coverUrl = '';

    _isLoadingOtherProfile = true;
    notifyListeners();

    ConnectionStatus apiStatus = ConnectionStatus.none;

    try {
      final response = await _connectionServices.getProfileNetwork(userId);
      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw is Map) {
          final root = Map<String, dynamic>.from(raw);
          final payloadMaps = _collectProfilePayloadMaps(root);
          final mergedPayload = payloadMaps.fold<Map<String, dynamic>>(
            {},
            (combined, map) => {...combined, ...map},
          );

          apiStatus = _connectionStatusFromPayload(mergedPayload);

          UserApp? fetched;
          final userJson = _buildUserJsonFromProfilePayload(payloadMaps, userId);
          if (userJson != null) {
            try {
              fetched = UserApp.fromJson(userJson);
              if (fetched.id.isEmpty) {
                fetched = fetched.copyWith(id: userId);
              }
            } catch (e, stackTrace) {
              debugPrint('UserApp.fromJson failed for profile: $e\n$stackTrace');
            }
          }

          if (fetched == null || !_hasRichProfile(fetched)) {
            for (final map in payloadMaps) {
              try {
                final connUser = ConnectionUserModel.fromJson(map);
                if (connUser.id.isEmpty && connUser.name.isEmpty) continue;
                final fromConn = _userAppFromConnectionUser(connUser);
                fetched = fetched == null
                    ? fromConn.copyWith(id: userId)
                    : _mergeUserProfiles(fetched, fromConn);
              } catch (_) {
                // Try the next payload shape.
              }
            }
          }

          if (fetched != null) {
            _currentUser = seedUser == null
                ? fetched
                : _mergeUserProfiles(seedUser, fetched);
            _syncMediaUrlsFromUser();
          }

          _connectionsCount =
              _readConnectionsCountFromPayloadMaps(payloadMaps);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading other user profile: $e\n$stackTrace');
    }

    _enrichFromKnownSources(userId);
    _enrichFromRequestProfiles(userId);

    _connectionStatus = await _resolveConnectionStatus(userId, apiStatus);
    _isLoadingOtherProfile = false;
    notifyListeners();
  }

  List<Map<String, dynamic>> _collectProfilePayloadMaps(
    Map<String, dynamic> root,
  ) {
    final maps = <Map<String, dynamic>>[];
    final seen = <String>{};

    void addMap(dynamic value) {
      if (value is! Map) return;
      final map = Map<String, dynamic>.from(value);
      final signature = map.entries
          .map((entry) => '${entry.key}:${entry.value.runtimeType}')
          .join('|');
      if (seen.add(signature)) {
        maps.add(map);
      }

      for (final key in const [
        'user',
        'profile',
        'connectedUser',
        'userProfile',
        'data',
        'counts',
      ]) {
        addMap(map[key]);
      }
    }

    addMap(root);
    addMap(root['data']);
    return maps;
  }

  Map<String, dynamic>? _buildUserJsonFromProfilePayload(
    List<Map<String, dynamic>> payloadMaps,
    String userId,
  ) {
    if (payloadMaps.isEmpty) return null;

    final merged = <String, dynamic>{'id': userId};
    for (final map in payloadMaps) {
      merged.addAll(map);
      for (final key in const ['user', 'profile', 'connectedUser', 'userProfile']) {
        final nested = map[key];
        if (nested is Map) {
          merged.addAll(Map<String, dynamic>.from(nested));
        }
      }
    }

    for (final map in payloadMaps) {
      for (final key in const ['experiences', 'educations', 'skills']) {
        if (merged[key] == null && map[key] != null) {
          merged[key] = map[key];
        }
      }
    }

    if (!_looksLikeUserMap(merged)) return null;
    return _normalizeUserJson(merged);
  }

  Map<String, dynamic> _normalizeUserJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);

    void alias(String target, List<String> sources) {
      if (_hasMeaningfulString(normalized[target])) return;
      for (final key in sources) {
        if (_hasMeaningfulString(normalized[key])) {
          normalized[target] = normalized[key];
          return;
        }
      }
    }

    alias('id', ['_id', 'userId']);
    alias('name', ['userName', 'username', 'fullName']);
    alias('photoURL', ['photoUrl', 'userPhotoUrl', 'avatar', 'profilePhotoUrl']);
    alias('coverImageUrl', [
      'coverImage',
      'coverUrl',
      'banner',
      'backgroundImage',
    ]);
    alias('headline', ['bio', 'about', 'summary']);
    alias('designation', ['title', 'jobTitle']);
    alias('company', ['organization', 'employer']);
    alias('department', ['fieldOfStudy', 'major']);
    alias('batch', ['graduationYear', 'passingYear', 'endYear']);
    alias('degree', ['qualification']);
    alias('instituteId', ['school', 'institute', 'college', 'university']);

    return normalized;
  }

  bool _looksLikeUserMap(Map<String, dynamic> map) {
    return map.containsKey('id') ||
        map.containsKey('_id') ||
        map.containsKey('userId') ||
        map.containsKey('name') ||
        map.containsKey('userName') ||
        map.containsKey('photoURL') ||
        map.containsKey('photoUrl');
  }

  bool _hasMeaningfulString(dynamic value) {
    if (value is! String) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    return lower != 'nill' && lower != 'null' && lower != 'undefined';
  }

  bool _hasRichProfile(UserApp user) {
    return user.experiences.isNotEmpty ||
        user.educations.isNotEmpty ||
        user.skillsList.isNotEmpty ||
        _hasMeaningfulString(user.headline) ||
        _hasMeaningfulString(user.designation) ||
        _hasMeaningfulString(user.department) ||
        _hasMeaningfulString(user.batch);
  }

  UserApp _userAppFromConnectionUser(ConnectionUserModel user) {
    return UserApp(
      id: user.id,
      name: user.name,
      photoURL: user.photoUrl,
      coverImageUrl: user.coverImageUrl,
      headline: user.headline,
      company: user.company,
      designation: user.designation,
      city: user.city,
      state: user.state,
      country: user.country,
      department: user.department,
      batch: user.batch,
      skills: user.skills,
      isVerified: user.isVerified,
    );
  }

  UserApp _mergeUserProfiles(UserApp seed, UserApp fetched) {
    String pick(String current, String incoming) =>
        _hasMeaningfulString(incoming) ? incoming : current;

    return fetched.copyWith(
      id: pick(seed.id, fetched.id),
      name: pick(seed.name, fetched.name),
      photoURL: pick(seed.photoURL, fetched.photoURL),
      coverImageUrl: pick(seed.coverImageUrl, fetched.coverImageUrl),
      headline: pick(seed.headline, fetched.headline),
      company: pick(seed.company, fetched.company),
      designation: pick(seed.designation, fetched.designation),
      department: pick(seed.department, fetched.department),
      batch: pick(seed.batch, fetched.batch),
      degree: pick(seed.degree, fetched.degree),
      instituteId: pick(seed.instituteId, fetched.instituteId),
      city: pick(seed.city, fetched.city),
      state: pick(seed.state, fetched.state),
      country: pick(seed.country, fetched.country),
      skills: pick(seed.skills, fetched.skills),
      linkedin: pick(seed.linkedin, fetched.linkedin),
      role: pick(seed.role, fetched.role),
      experiences:
          fetched.experiences.isNotEmpty ? fetched.experiences : seed.experiences,
      educations:
          fetched.educations.isNotEmpty ? fetched.educations : seed.educations,
      isVerified: fetched.isVerified || seed.isVerified,
      userVerified: fetched.userVerified || seed.userVerified,
    );
  }

  int _readConnectionsCountFromPayloadMaps(
    List<Map<String, dynamic>> payloadMaps,
  ) {
    var best = 0;
    for (final map in payloadMaps) {
      best = _maxConnectionCount(best, _readConnectionsCount(map));
      for (final key in const [
        'user',
        'profile',
        'connectedUser',
        'userProfile',
        'data',
        'counts',
      ]) {
        final nested = map[key];
        if (nested is Map) {
          best = _maxConnectionCount(
            best,
            _readConnectionsCount(Map<String, dynamic>.from(nested)),
          );
        }
      }
    }
    return best;
  }

  int _maxConnectionCount(int current, int candidate) {
    if (candidate > current) return candidate;
    return current;
  }

  int _readConnectionsCount(Map<String, dynamic> map) {
    for (final key in const [
      'connectionsCount',
      'connectionCount',
      'connections',
      'totalConnections',
      'totalConnectionCount',
      'networkCount',
      'networkSize',
      'friendsCount',
      'connectionsTotal',
      'totalCount',
    ]) {
      final value = map[key];
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
    }

    final counts = map['counts'];
    if (counts is Map) {
      return _readConnectionsCount(Map<String, dynamic>.from(counts));
    }

    return 0;
  }

  int _readConnectionsTotalFromApiResponse(dynamic data) {
    if (data is! Map) return 0;
    final map = Map<String, dynamic>.from(data);

    final direct = _readConnectionsCount(map);
    if (direct > 0) return direct;

    for (final key in const ['total', 'count']) {
      final value = map[key];
      if (value is num && value > 0) return value.toInt();
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null && parsed > 0) return parsed;
      }
    }

    final nested = map['data'];
    if (nested is Map) {
      return _readConnectionsCountFromPayloadMaps([
        Map<String, dynamic>.from(nested),
      ]);
    }
    return 0;
  }

  void _syncMediaUrlsFromUser() {
    final user = _currentUser;
    if (user == null) return;
    // Always sync to the latest resolved user to avoid showing
    // the previous profile's cached cover/photo.
    _photoUrl = user.photoURL;
    _coverUrl = user.coverImageUrl;
  }

  ConnectionUserModel? _findKnownConnectionUser(String userId) {
    final targetId = _resolveProfileUserId(userId.trim());
    if (targetId.isEmpty) return null;

    final lists = <List<ConnectionUserModel>>[];
    if (Get.isRegistered<ConnectionController>()) {
      final controller = Get.find<ConnectionController>();
      lists.add(controller.suggestions.toList());
      lists.add(controller.connections.toList());
    }

    for (final suggestions in lists) {
      for (final user in suggestions) {
        if (user.id.trim() == targetId) return user;
      }
    }

    return _findConnectionUserInRequestLists(targetId);
  }

  ConnectionUserModel? _findConnectionUserInRequestLists(String userId) {
    final targetId = userId.trim();
    if (targetId.isEmpty) return null;

    List<ConnectionRequestModel> sent = const [];
    List<ConnectionRequestModel> received = const [];

    if (Get.isRegistered<ConnectionController>()) {
      final controller = Get.find<ConnectionController>();
      sent = controller.sentRequests.toList();
      received = controller.conRequests.toList();
    }

    for (final request in received) {
      if (request.senderId.trim() != targetId) continue;
      return ConnectionUserModel(
        id: request.senderId,
        name: request.senderName,
        photoUrl: request.senderPhotoUrl,
        coverImageUrl: '',
        headline: request.senderHeadline,
        company: '',
        mutualConnections: 0,
        connectionStatus: network.ConnectionStatus.pending,
      );
    }

    for (final request in sent) {
      if (request.receiverId.trim() != targetId) continue;
      return ConnectionUserModel(
        id: request.receiverId,
        name: request.receiverName,
        photoUrl: request.receiverPhotoUrl,
        coverImageUrl: '',
        headline: request.receiverHeadline,
        company: '',
        mutualConnections: 0,
        connectionStatus: network.ConnectionStatus.pending,
      );
    }

    return null;
  }

  String _resolveProfileUserId(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) return trimmed;

    if (!Get.isRegistered<ConnectionController>()) return trimmed;
    final controller = Get.find<ConnectionController>();

    for (final request in controller.conRequests) {
      if (request.id.trim() == trimmed && request.senderId.trim().isNotEmpty) {
        return request.senderId.trim();
      }
    }
    for (final request in controller.sentRequests) {
      if (request.id.trim() == trimmed &&
          request.receiverId.trim().isNotEmpty) {
        return request.receiverId.trim();
      }
    }

    return trimmed;
  }

  void _enrichFromKnownSources(String userId) {
    final hint = _findKnownConnectionUser(userId);
    if (hint == null) return;

    final hintUser = _userAppFromConnectionUser(hint).copyWith(
      id: hint.id.trim().isNotEmpty ? hint.id.trim() : userId.trim(),
    );
    _currentUser = _currentUser == null
        ? hintUser
        : _mergeUserProfiles(_currentUser!, hintUser);
    _syncMediaUrlsFromUser();
  }

  void _enrichFromRequestProfiles(String userId) {
    if (!Get.isRegistered<ConnectionController>()) return;
    final targetId = userId.trim();
    if (targetId.isEmpty) return;

    final controller = Get.find<ConnectionController>();

    for (final request in controller.conRequests) {
      if (request.senderId.trim() != targetId) continue;
      _mergeRequestPartyProfile(request.senderProfile, targetId);
      return;
    }

    for (final request in controller.sentRequests) {
      if (request.receiverId.trim() != targetId) continue;
      _mergeRequestPartyProfile(request.receiverProfile, targetId);
      return;
    }
  }

  void _mergeRequestPartyProfile(
    Map<String, dynamic> party,
    String userId,
  ) {
    if (party.isEmpty) return;

    try {
      final normalized = _normalizeUserJson({...party, 'id': userId});
      final parsed = UserApp.fromJson(normalized);
      _currentUser = _currentUser == null
          ? parsed
          : _mergeUserProfiles(_currentUser!, parsed);
      _syncMediaUrlsFromUser();
    } catch (e, stackTrace) {
      debugPrint('Failed to parse request party profile: $e\n$stackTrace');
    }
  }

  Future<ConnectionStatus> _resolveConnectionStatus(
    String userId,
    ConnectionStatus apiStatus,
  ) async {
    if (apiStatus == ConnectionStatus.accepted ||
        apiStatus == ConnectionStatus.pendingReceived) {
      return apiStatus;
    }

    final fromMyNetwork = await _connectionStatusFromRequestLists(userId);
    if (fromMyNetwork == ConnectionStatus.accepted) {
      return ConnectionStatus.accepted;
    }

    final fromSuggestions = _connectionStatusFromSuggestionLists(userId);
    if (fromSuggestions != null) return fromSuggestions;

    if (fromMyNetwork != null) return fromMyNetwork;

    if (apiStatus == ConnectionStatus.pendingSent) return apiStatus;
    return apiStatus;
  }

  ConnectionStatus? _connectionStatusFromSuggestionLists(String userId) {
    final targetId = userId.trim();
    if (targetId.isEmpty) return null;

    final lists = <List<ConnectionUserModel>>[];
    if (Get.isRegistered<ConnectionController>()) {
      final controller = Get.find<ConnectionController>();
      lists.add(controller.suggestions.toList());
      lists.add(controller.connections.toList());
    }

    for (final suggestions in lists) {
      for (final user in suggestions) {
        if (user.id.trim() != targetId) continue;
        switch (user.connectionStatus.name) {
          case 'accepted':
            return ConnectionStatus.accepted;
          case 'pending':
            return ConnectionStatus.pendingSent;
          case 'none':
            continue;
        }
      }
    }
    return null;
  }

  Future<ConnectionStatus?> _connectionStatusFromRequestLists(
    String userId,
  ) async {
    final targetId = userId.trim();
    if (targetId.isEmpty) return null;

    List<ConnectionRequestModel> sent = const [];
    List<ConnectionRequestModel> received = const [];
    List<ConnectionUserModel> connections = const [];

    if (Get.isRegistered<ConnectionController>()) {
      final controller = Get.find<ConnectionController>();
      await controller.fetchSentRequests(forceRefresh: true);
      await controller.fetchRequests(forceRefresh: true);
      sent = controller.sentRequests.toList();
      received = controller.conRequests.toList();
      connections = controller.connections.toList();
    } else {
      try {
        final sentResponse = await _connectionServices.getSentRequests();
        sent = _extractRequestList(sentResponse.data);
        final receivedResponse = await _connectionServices.getRequests();
        received = _extractRequestList(receivedResponse.data);
        final connectionsResponse = await _connectionServices.getConnections();
        connections = _extractConnectionList(connectionsResponse.data)
            .whereType<Map<String, dynamic>>()
            .map(ConnectionUserModel.fromConnectionRecord)
            .toList();
      } catch (e, stackTrace) {
        debugPrint('Error loading request lists for profile: $e\n$stackTrace');
      }
    }

    for (final connection in connections) {
      if (connection.id.trim() == targetId) {
        return ConnectionStatus.accepted;
      }
    }

    for (final request in received) {
      if (request.senderId.trim() == targetId &&
          request.status.name != 'none') {
        return ConnectionStatus.pendingReceived;
      }
    }

    for (final request in sent) {
      if (request.receiverId.trim() == targetId) {
        return ConnectionStatus.pendingSent;
      }
    }

    return null;
  }

  List<ConnectionRequestModel> _extractRequestList(dynamic data) {
    final jsonList = _extractConnectionList(data);
    return jsonList
        .whereType<Map<String, dynamic>>()
        .map(ConnectionRequestModel.fromJson)
        .toList();
  }

  Future<void> _refreshGlobalConnectionRequests() async {
    if (!Get.isRegistered<ConnectionController>()) return;
    final controller = Get.find<ConnectionController>();
    await controller.fetchSentRequests(forceRefresh: true);
    await controller.fetchRequests(forceRefresh: true);
  }

  void _markSuggestionPending(String userId) {
    _updateSuggestionConnectionStatus(
      userId,
      network.ConnectionStatus.pending,
    );
  }

  void _markSuggestionAvailable(String userId) {
    _updateSuggestionConnectionStatus(
      userId,
      network.ConnectionStatus.none,
    );
  }

  void _updateSuggestionConnectionStatus(
    String userId,
    network.ConnectionStatus status,
  ) {
    final targetId = userId.trim();
    if (targetId.isEmpty) return;

    void apply(List<ConnectionUserModel> suggestions) {
      final index = suggestions.indexWhere((user) => user.id.trim() == targetId);
      if (index == -1) return;
      final user = suggestions[index];
      suggestions[index] = ConnectionUserModel(
        id: user.id,
        name: user.name,
        photoUrl: user.photoUrl,
        coverImageUrl: user.coverImageUrl,
        headline: user.headline,
        designation: user.designation,
        company: user.company,
        mutualConnections: user.mutualConnections,
        connectionStatus: status,
        city: user.city,
        state: user.state,
        country: user.country,
        department: user.department,
        batch: user.batch,
        skills: user.skills,
        isVerified: user.isVerified,
      );
    }

    if (Get.isRegistered<ConnectionController>()) {
      apply(Get.find<ConnectionController>().suggestions);
    }
  }

  bool _isIncomingRequest(Map<String, dynamic> map) {
    for (final key in const ['direction', 'requestDirection', 'connectionDirection']) {
      final value = map[key]?.toString().trim().toLowerCase() ?? '';
      if (value.contains('received') ||
          value.contains('incoming') ||
          value.contains('inbound')) {
        return true;
      }
    }
    return false;
  }

  ConnectionStatus _connectionStatusFromPayload(Map<String, dynamic> map) {
    final sources = <Map<String, dynamic>>[map];
    for (final key in const [
      'connection',
      'request',
      'connectionRequest',
      'relationship',
    ]) {
      final nested = map[key];
      if (nested is Map<String, dynamic>) {
        sources.add(nested);
      } else if (nested is Map) {
        sources.add(Map<String, dynamic>.from(nested));
      }
    }

    for (final source in sources) {
      final resolved = _connectionStatusFromMap(source);
      if (resolved != ConnectionStatus.none) return resolved;
    }
    return ConnectionStatus.none;
  }

  ConnectionStatus _connectionStatusFromMap(Map<String, dynamic> map) {
    String readStatus() {
      for (final key in [
        'connectionStatus',
        'status',
        'relationship',
        'connectionState',
      ]) {
        final value = map[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim().toLowerCase();
        }
      }
      return '';
    }

    final status = readStatus();
    if (status.contains('accept') || status == 'connected') {
      return ConnectionStatus.accepted;
    }
    if (status.contains('pending') || status.contains('sent')) {
      if (status.contains('received') ||
          status.contains('incoming') ||
          _isIncomingRequest(map)) {
        return ConnectionStatus.pendingReceived;
      }
      return ConnectionStatus.pendingSent;
    }
    if (status.contains('received') || status.contains('incoming')) {
      return ConnectionStatus.pendingReceived;
    }

    try {
      final connUser = ConnectionUserModel.fromJson(map);
      switch (connUser.connectionStatus.name) {
        case 'accepted':
          return ConnectionStatus.accepted;
        case 'pending':
          return _isIncomingRequest(map)
              ? ConnectionStatus.pendingReceived
              : ConnectionStatus.pendingSent;
        case 'none':
          return ConnectionStatus.none;
        default:
          return ConnectionStatus.none;
      }
    } catch (_) {
      return ConnectionStatus.none;
    }
  }

  /// Loads accepted connections for the profile user.
  Future<void> loadConnections() async {
    if (!isOwnProfile) {
      _followers = [];
      _followersCount = 0;
      notifyListeners();
      return;
    }

    try {
      _isLoadingNetwork = true;
      notifyListeners();

      final response = await _connectionServices.getConnections();
      final jsonList = _extractConnectionList(response.data);
      _followers = jsonList
          .whereType<Map<String, dynamic>>()
          .map(ConnectionUserModel.fromConnectionRecord)
          .toList();

      final totalFromApi = _readConnectionsTotalFromApiResponse(response.data);
      _connectionsCount =
          totalFromApi > 0 ? totalFromApi : _followers.length;
      _followersCount = _connectionsCount;
    } catch (e, stackTrace) {
      debugPrint('Error loading connections: $e\n$stackTrace');
    } finally {
      _isLoadingNetwork = false;
      notifyListeners();
    }
  }

  List<dynamic> _extractConnectionList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in const ['data', 'connections', 'items']) {
        final value = data[key];
        if (value is List) return value;
      }
      final nested = data['data'];
      if (nested is List) return nested;
      if (nested is Map<String, dynamic>) {
        for (final key in const ['connections', 'items', 'data']) {
          final value = nested[key];
          if (value is List) return value;
        }
      }
    }
    return const [];
  }

  /// Loads the current user's posts and aggregates reaction counts.
  Future<void> loadSelfPosts() async {
    final userId = _currentUser?.id ?? '';
    if (userId.isEmpty) {
      debugPrint('Cannot load posts: userId is empty');
      return;
    }

    try {
      await _postController.fetchUserPosts(userId, true);

      final posts = List<PostModel>.from(_postController.selfAllPosts);
      _selfPosts = posts;
      _likesCount = posts.fold<int>(
        0,
        (sum, post) => sum + post.likes + post.loves + post.claps,
      );
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Error loading self posts: $e\n$stackTrace');
    }
  }

  /// Returns the label text for the primary action button based on connection status.
  String primaryActionLabel() {
    if (isOwnProfile) return 'Edit Profile';
    switch (_connectionStatus) {
      case ConnectionStatus.accepted:
        return 'Connected';
      case ConnectionStatus.pendingSent:
        return 'Pending';
      case ConnectionStatus.pendingReceived:
        return 'Requested You';
      case ConnectionStatus.self:
      case ConnectionStatus.none:
        return 'Connect';
    }
  }

  /// Validates if the given photo URL is valid and not a placeholder.
  bool hasValidPhotoUrl(String? url) {
    if (url == null) return false;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    if (lower == 'nill' || lower == 'null' || lower == 'undefined') return false;
    return true;
  }

  /// Validates if the given cover URL is valid and not a placeholder.
  bool hasValidCoverUrl(String? url) {
    if (url == null) return false;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    if (lower == 'nill' || lower == 'null' || lower == 'undefined') return false;
    return true;
  }

  /// Handles the primary action button (Edit Profile or Connect).
  /// Returns true if the action succeeded, false otherwise.
  Future<bool> handlePrimaryAction() async {
    if (isOwnProfile) {
      await onMenuSelected('edit_profile');
      return true;
    }

    if (_connectionStatus == ConnectionStatus.pendingReceived) {
      AppSnackbar.info('This user has already sent you a connection request.');
      return false;
    }

    if (_connectionStatus != ConnectionStatus.none || _isSendingRequest) {
      return false;
    }

    final userId = _currentUser?.id ?? '';
    if (userId.isEmpty) {
      debugPrint('Cannot send connection request: userId is empty');
      return false;
    }

    try {
      _isSendingRequest = true;
      notifyListeners();

      final response = await _connectionServices.sendRequest(userId);
      if (response.statusCode == 200 || response.statusCode == 201) {
        _connectionStatus = ConnectionStatus.pendingSent;
        _markSuggestionPending(userId);
        await _refreshGlobalConnectionRequests();
        AppSnackbar.success('Connection request sent');
        return true;
      } else {
        debugPrint(
            'Failed to send connection request: ${response.statusCode}');
        AppSnackbar.error('Unable to send connection request');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error sending connection request: $e\n$stackTrace');
      AppSnackbar.error('Unable to send connection request');
      return false;
    } finally {
      _isSendingRequest = false;
      notifyListeners();
    }
  }

  /// Removes an established connection with this profile user.
  Future<bool> disconnectConnection() async {
    if (_connectionStatus != ConnectionStatus.accepted || _isDisconnecting) {
      return false;
    }

    final userId = _currentUser?.id.trim() ?? '';
    if (userId.isEmpty) {
      debugPrint('Cannot disconnect: userId is empty');
      return false;
    }

    try {
      _isDisconnecting = true;
      notifyListeners();

      final response =
          await _connectionServices.updateRequestStatus(userId, 'disconnect');
      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        _connectionStatus = ConnectionStatus.none;
        _markSuggestionAvailable(userId);
        _removeFromGlobalConnections(userId);
        await _refreshGlobalConnectionRequests();
        if (Get.isRegistered<ConnectionController>()) {
          await Get.find<ConnectionController>()
              .fetchConnections(forceRefresh: true);
        }
        AppSnackbar.success('Connection removed');
        return true;
      }

      debugPrint('Failed to disconnect: ${response.statusCode}');
      AppSnackbar.error('Unable to remove connection');
      return false;
    } catch (e, stackTrace) {
      debugPrint('Error disconnecting: $e\n$stackTrace');
      AppSnackbar.error('Unable to remove connection');
      return false;
    } finally {
      _isDisconnecting = false;
      notifyListeners();
    }
  }

  void _removeFromGlobalConnections(String userId) {
    if (!Get.isRegistered<ConnectionController>()) return;
    final controller = Get.find<ConnectionController>();
    controller.connections.removeWhere((user) => user.id.trim() == userId.trim());
  }

  /// Withdraws a pending connection request sent to this profile user.
  Future<bool> withdrawPendingRequest() async {
    if (_connectionStatus != ConnectionStatus.pendingSent ||
        _isWithdrawingRequest) {
      return false;
    }

    final userId = _currentUser?.id.trim() ?? '';
    if (userId.isEmpty) {
      debugPrint('Cannot withdraw request: userId is empty');
      return false;
    }

    try {
      _isWithdrawingRequest = true;
      notifyListeners();

      final response =
          await _connectionServices.updateRequestStatus(userId, 'cancel');
      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        _connectionStatus = ConnectionStatus.none;
        _markSuggestionAvailable(userId);
        await _refreshGlobalConnectionRequests();
        AppSnackbar.success('Connection request withdrawn');
        return true;
      }

      debugPrint('Failed to withdraw connection request: ${response.statusCode}');
      AppSnackbar.error('Unable to withdraw connection request');
      return false;
    } catch (e, stackTrace) {
      debugPrint('Error withdrawing connection request: $e\n$stackTrace');
      AppSnackbar.error('Unable to withdraw connection request');
      return false;
    } finally {
      _isWithdrawingRequest = false;
      notifyListeners();
    }
  }

  /// Updates the user's profile photo from the specified image source.
  /// Returns true if the update succeeded, false otherwise.
  Future<bool> changeProfilePhoto(ImageSource source) async {
    if (_currentUser == null || _currentUser!.id.isEmpty) {
      debugPrint('Cannot update photo: user not available');
      return false;
    }

    try {
      final pickedImage =
          await _imagePicker.pickImage(source: source, imageQuality: 30);
      if (pickedImage == null) return false;

      final cropped = await ProfileImageCrop.crop(pickedImage.path);

      if (cropped == null) return false;

      _isUpdatingPhoto = true;
      notifyListeners();

      final uploadedUrl = await _uploadService.uploadFile(cropped.path);
      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        debugPrint('Image upload returned empty URL');
        throw Exception('Image upload failed');
      }

      final response = await _authServices.updateProfile(
        name: _currentUser?.name ?? 'User',
        photoURL: uploadedUrl,
      );

      if (response.statusCode == 200) {
        _photoUrl = uploadedUrl;
        _currentUser = _currentUser?.copyWith(photoURL: uploadedUrl);

        final current = _navigationController.currentUser.value;
        if (current != null) {
          _navigationController.currentUser.value =
              current.copyWith(photoURL: uploadedUrl);
        }

        AppSnackbar.success('Profile picture updated');
        return true;
      } else {
        debugPrint('Profile update failed: ${response.statusCode}');
        AppSnackbar.error('Unable to update profile picture');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error updating profile photo: $e\n$stackTrace');
      AppSnackbar.error('Unable to update profile picture');
      return false;
    } finally {
      _isUpdatingPhoto = false;
      notifyListeners();
    }
  }

  /// Removes the user's profile photo.
  /// Returns true if the removal succeeded, false otherwise.
  Future<bool> removeProfilePhoto() async {
    if (_currentUser == null || _currentUser!.id.isEmpty) {
      debugPrint('Cannot remove photo: user not available');
      return false;
    }

    try {
      _isUpdatingPhoto = true;
      notifyListeners();

      final response = await _authServices.updateProfile(
        name: _currentUser?.name ?? 'User',
        photoURL: 'Nill',
      );

      if (response.statusCode == 200) {
        _photoUrl = 'Nill';
        _currentUser = _currentUser?.copyWith(photoURL: 'Nill');

        final current = _navigationController.currentUser.value;
        if (current != null) {
          _navigationController.currentUser.value =
              current.copyWith(photoURL: 'Nill');
        }

        AppSnackbar.success('Profile picture removed');
        return true;
      } else {
        debugPrint('Profile removal failed: ${response.statusCode}');
        AppSnackbar.error('Unable to remove profile picture');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error removing profile photo: $e\n$stackTrace');
      AppSnackbar.error('Unable to remove profile picture');
      return false;
    } finally {
      _isUpdatingPhoto = false;
      notifyListeners();
    }
  }

  /// Updates the user's profile cover image from the specified image source.
  Future<bool> changeCoverPhoto(ImageSource source) async {
    if (_currentUser == null || _currentUser!.id.isEmpty) {
      debugPrint('Cannot update cover: user not available');
      return false;
    }

    try {
      final pickedImage =
          await _imagePicker.pickImage(source: source, imageQuality: 85);
      if (pickedImage == null) return false;

      final cropped = await ProfileImageCrop.cropCover(pickedImage.path);
      if (cropped == null) return false;

      _isUpdatingCover = true;
      notifyListeners();

      final uploadedUrl = await _uploadService.uploadFile(cropped.path);
      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        debugPrint('Cover upload returned empty URL');
        throw Exception('Cover upload failed');
      }

      final response = await _authServices.updateCoverImage(
        coverImageUrl: uploadedUrl,
      );

      if (response.statusCode == 200) {
        _coverUrl = uploadedUrl;
        _currentUser = _currentUser?.copyWith(coverImageUrl: uploadedUrl);

        final current = _navigationController.currentUser.value;
        if (current != null) {
          _navigationController.currentUser.value =
              current.copyWith(coverImageUrl: uploadedUrl);
        }

        AppSnackbar.success('Cover photo updated');
        return true;
      } else {
        debugPrint('Cover update failed: ${response.statusCode}');
        AppSnackbar.error('Unable to update cover photo');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error updating cover photo: $e\n$stackTrace');
      AppSnackbar.error('Unable to update cover photo');
      return false;
    } finally {
      _isUpdatingCover = false;
      notifyListeners();
    }
  }

  /// Removes the user's profile cover image.
  Future<bool> removeCoverPhoto() async {
    if (_currentUser == null || _currentUser!.id.isEmpty) {
      debugPrint('Cannot remove cover: user not available');
      return false;
    }

    try {
      _isUpdatingCover = true;
      notifyListeners();

      final response = await _authServices.updateCoverImage(
        coverImageUrl: 'Nill',
      );

      if (response.statusCode == 200) {
        _coverUrl = '';
        _currentUser = _currentUser?.copyWith(coverImageUrl: '');

        final current = _navigationController.currentUser.value;
        if (current != null) {
          _navigationController.currentUser.value =
              current.copyWith(coverImageUrl: '');
        }

        AppSnackbar.success('Cover photo removed');
        return true;
      } else {
        debugPrint('Cover removal failed: ${response.statusCode}');
        AppSnackbar.error('Unable to remove cover photo');
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('Error removing cover photo: $e\n$stackTrace');
      AppSnackbar.error('Unable to remove cover photo');
      return false;
    } finally {
      _isUpdatingCover = false;
      notifyListeners();
    }
  }

  /// Handles menu selections for edit profile and logout.
  Future<void> onMenuSelected(String value) async {
    if (value == 'edit_profile') {
      if (_currentUser == null) {
        debugPrint('Cannot edit profile: user not available');
        AppSnackbar.error('User profile not available');
        return;
      }

      await Get.toNamed(AppRoutes.profileCreation, arguments: _currentUser!);

      try {
        await _navigationController.getUser();
        final refreshed = _navigationController.currentUser.value;
        if (refreshed != null) {
          _currentUser = refreshed;
          _photoUrl = refreshed.photoURL;
          _coverUrl = refreshed.coverImageUrl;
          _connectionStatus =
              isOwnProfile ? ConnectionStatus.self : _connectionStatus;
          notifyListeners();
          await Future.wait([
            loadSelfPosts(),
            loadConnections(),
          ]);
        }
      } catch (e, stackTrace) {
        debugPrint('Error refreshing user after edit: $e\n$stackTrace');
      }
      return;
    }

    if (value != 'logout') return;

    try {
      await _navigationController.logout();
    } catch (e, stackTrace) {
      debugPrint('Error during logout: $e\n$stackTrace');
      AppSnackbar.error('Logout failed');
    }
  }
}