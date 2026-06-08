import 'package:alconnect/core/network/api_client.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:convert';
import 'open_chat_state.dart';

import '../app/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/api_constants.dart';
import '../core/contracts/service_contracts.dart';

/// Centralised Firebase Cloud Messaging integration.
///
/// Responsibilities:
///  - Requesting notification permission (Android 13+ / iOS).
///  - Obtaining the FCM device token and registering it with the backend.
///  - Showing foreground messages as system-style local notifications.
///  - Handling notification taps when the app is in the background or
///    was launched from a terminated state.
///
/// Register as a dependency via [AppBindings] and call [initialize] once
/// from [AppBindings.dependencies] (or lazily on first use).
class NotificationService with WidgetsBindingObserver implements INotificationService {
  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'alconnect_notifications',
    '${AppConstants.appName} Notifications',
    description: 'General notifications for ${AppConstants.appName}',
    importance: Importance.high,
    playSound: true,
  );

  final FirebaseMessaging _messaging;
  final ApiService _apiService;
  final ITokenService _tokenService;
  final INotificationEventDelegate _eventDelegate;
  final FlutterLocalNotificationsPlugin _localNotifications;
  Future<void>? _initializeFuture;
  bool _lifecycleObserverAttached = false;

  NotificationService({
    required FirebaseMessaging messaging,
    required ApiService apiService,
    required ITokenService tokenService,
    required INotificationEventDelegate eventDelegate,
    FlutterLocalNotificationsPlugin? localNotifications,
  })  : _messaging = messaging,
        _apiService = apiService,
        _tokenService = tokenService,
        _eventDelegate = eventDelegate,
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin();

  /// Call once after the user is authenticated.
  ///
  /// Order matters:
  ///  1. Request runtime permission.
  ///  2. Fetch + register the device token with the backend.
  ///  3. Subscribe to foreground / tap events.
  @override
  Future<void> initialize() async {
    if (_initializeFuture != null) {
      return _initializeFuture;
    }

    _initializeFuture = _initializeInternal();
    return _initializeFuture;
  }

  Future<void> _initializeInternal() async {
    _attachLifecycleObserver();
    await _requestPermission();
    await _initializeLocalNotifications();
    await _registerToken();
    _listenForeground();
    _listenBackgroundTap();
    await _handleInitialMessage();
  }

  void _attachLifecycleObserver() {
    if (_lifecycleObserverAttached) return;
    WidgetsBinding.instance.addObserver(this);
    _lifecycleObserverAttached = true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncMissedNotifications();
    }
  }

  Future<void> _syncMissedNotifications() async {
    try {
      final storedToken = await _tokenService.getAccessToken();
      if (storedToken == null || storedToken.isEmpty) return;

      final fcmToken = await _messaging.getToken();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        await _sendTokenToBackend(fcmToken);
      }

      await _eventDelegate.syncOnResume();
    } catch (_) {
      // Non-fatal: sync will be retried next resume.
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final rawPayload = response.payload;
        if (rawPayload == null || rawPayload.isEmpty) return;

        try {
          final decoded = jsonDecode(rawPayload);
          if (decoded is Map<String, dynamic>) {
            _handleDataTap(decoded);
          }
        } catch (_) {
          // Ignore malformed payloads.
        }
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  // ---------------------------------------------------------------------------
  // Permission
  // ---------------------------------------------------------------------------

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // DENIED — no need to proceed; silent failure is fine for optional feature.
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return;
    }
  }

  // ---------------------------------------------------------------------------
  // Token management
  // ---------------------------------------------------------------------------

  Future<void> _registerToken() async {
    // On iOS / macOS we need the APNs token first.
    await _messaging.getAPNSToken();

    final token = await _messaging.getToken();
    if (token != null) {
      await _sendTokenToBackend(token);
    }

    // Keep the token fresh — FCM may rotate it.
    _messaging.onTokenRefresh.listen(_sendTokenToBackend);
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      // Skip if not authenticated yet (no stored token).
      final storedToken = await _tokenService.getAccessToken();
      if (storedToken == null) return;

      await _apiService.post(
        ApiConstants.urlFcmToken,
        {
          'token': token,
          'platform': _platformName(),
        },
      );
    } catch (_) {
      // Non-fatal — the token will be retried on next launch.
    }
  }

  String _platformName() {
    if (kIsWeb) return 'web';

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'android';
    }
  }

  // ---------------------------------------------------------------------------
  // Foreground messages
  // ---------------------------------------------------------------------------

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification == null) return;

      // Suppress notification if message is for currently open chat
      final data = message.data;
      final type = (data['type'] as String?)?.toUpperCase();
      final chatId = (data['chatId'] as String?)?.trim();
      final openChatId = OpenChatState.instance.openChatId;
      if (type == 'MESSAGE' && chatId != null && chatId.isNotEmpty && openChatId == chatId) {
        // Do not show notification if user is viewing this chat
        _eventDelegate.syncOnResume();
        return;
      }

      final title = notification.title ?? AppConstants.appName;
      final body = notification.body ?? '';

      final dataPayload = jsonEncode(message.data);

      _localNotifications.show(
        message.hashCode,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: AppColors.primary,
            playSound: true,
            enableVibration: true,
            ticker: '${AppConstants.appName} notification',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.active,
          ),
        ),
        payload: dataPayload,
      );

      // Keep in-app notification list and unread badge in sync immediately.
      _eventDelegate.syncOnResume();
    });
  }

  // ---------------------------------------------------------------------------
  // Background tap (app in background, user taps notification)
  // ---------------------------------------------------------------------------

  void _listenBackgroundTap() {
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);
  }

  // Terminated state: app launched by tapping a notification.
  Future<void> _handleInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      _handleDataTap(message.data);
    }
  }

  /// Navigate to the relevant screen based on message [data].
  void _handleMessageTap(RemoteMessage message) {
    _handleDataTap(message.data);
  }

  void _handleDataTap(Map<String, dynamic> data) {
    _eventDelegate.handleNotificationTap(data);
  }
}
