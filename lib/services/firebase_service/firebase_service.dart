import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:aavak_egs/firebase_options.dart';
import 'package:aavak_egs/utils/logs_utils.dart';
import 'package:aavak_egs/api/api_const.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (message.notification != null) {
    debugPrint("Handling a background message: ${message.toMap().toString()}");
  }
}

class FirebaseService {
  FirebaseService._();

  static FirebaseService? _instance;

  static FirebaseService get instance {
    _instance ??= FirebaseService._();
    return _instance!;
  }

  late FirebaseMessaging _messaging;
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  // Cache FCM token to avoid unnecessary requests
  String? _cachedFcmToken;
  final Map<String, StreamSubscription> _subscriptions = {};

  // Track subscribed topics to avoid duplicate subscriptions
  final Set<String> _subscribedTopics = {};

  // Channel configurations
  String get channelIdDefault => "channel_id_default";
  String get channelId => "channel_id_app";
  String get channelName => "High Importance Notifications";
  String get channelDescription => "This channel is used for important notifications.";

  /// Initialize Firebase services
  Future<void> init() async {
    try {
      // Initialize Firebase core first
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

      // Initialize notification service in parallel with other Firebase services
      await _initializeNotifications();

      // Subscribe to default topics
      await subscribeTopic(topic: "all");

      LogsUtils.debug(
        "Firebase services initialized successfully",
        name: "FirebaseService",
      );

      getToken();
    } catch (e) {
      LogsUtils.error(
        "Error initializing Firebase services: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }

  /// Initialize notification services
  Future<void> _initializeNotifications() async {
    try {
      _messaging = FirebaseMessaging.instance;
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

      // Request permissions based on platform
      if (Platform.isIOS) {
        await _requestIosNotificationPermission();
      } else if (Platform.isAndroid) {
        await _requestAndroidNotificationPermission();
      }

      // Initialize local notifications
      await _flutterLocalNotificationsPlugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          ),
        ),
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      );

      // Create notification channel on Android
      if (Platform.isAndroid) {
        await _createAndroidNotificationChannel();
      }

      // Setup listeners
      _setupNotificationListeners();

      LogsUtils.debug(
        "Notification services initialized successfully",
        name: "FirebaseService",
      );
    } catch (e) {
      LogsUtils.error(
        "Error initializing notification services: ${e.toString()}",
        name: "FirebaseService",
      );
      // Continue execution even if notification setup fails
    }
  }

  /// Create notification channel for Android
  Future<void> _createAndroidNotificationChannel() async {
    try {
      final androidNotificationPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      await androidNotificationPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          channelId, // id
          channelName, // title
          description: channelDescription,
          importance: Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      );

      LogsUtils.debug("Android notification channel created", name: "FirebaseService");
    } catch (e) {
      LogsUtils.error(
        "Error creating Android notification channel: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }

  /// Request notification permission for iOS
  Future<void> _requestIosNotificationPermission() async {
    try {
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      LogsUtils.debug(
        "iOS notification permission status: ${settings.authorizationStatus.name}",
        name: "FirebaseService",
      );

      // Set foreground notification presentation options for iOS
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      LogsUtils.error(
        "Error requesting iOS notification permission: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }

  /// Request notification permission for Android
  Future<void> _requestAndroidNotificationPermission() async {
    try {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      LogsUtils.debug(
        "Android notification permission requested",
        name: "FirebaseService",
      );
    } catch (e) {
      LogsUtils.error(
        "Error requesting Android notification permission: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }

  /// Get FCM token with caching
  Future<String> getToken() async {
    try {
      if (_cachedFcmToken != null) {
        return _cachedFcmToken!;
      }

      _cachedFcmToken = await _messaging.getToken();
      LogsUtils.debug(
        "FCM token retrieved: ${_cachedFcmToken?.substring(0, 10)}...",
        name: "FirebaseService",
      );
      return _cachedFcmToken ?? "";
    } catch (e) {
      LogsUtils.error(
        "Error retrieving FCM token: ${e.toString()}",
        name: "FirebaseService",
      );
      return "";
    }
  }

  /// Setup notification listeners
  void _setupNotificationListeners() {
    // Background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground message handler
    _subscriptions['onMessage'] = FirebaseMessaging.onMessage.listen(_onMessage);

    // App opened from notification handler
    _subscriptions['onMessageOpenedApp'] = FirebaseMessaging.onMessageOpenedApp.listen(
      _onMessageOpenedApp,
    );

    LogsUtils.debug("Notification listeners set up", name: "FirebaseService");
  }

  /// Handle foreground message
  void _onMessage(RemoteMessage message) {
    LogsUtils.debug(
      "Foreground message received: ${message.messageId}",
      name: "FirebaseService",
    );

    // Handle foreground notification here
    // You can show local notification or update UI
  }

  /// Handle notification when app is opened from notification
  void _onMessageOpenedApp(RemoteMessage message) {
    LogsUtils.debug(
      "App opened from notification: ${message.messageId}",
      name: "FirebaseService",
    );

    // Handle navigation based on notification data
    // Example: Get.toNamed(RouterUtils.someRoute);
  }

  /// Handle notification tap
  void onDidReceiveNotificationResponse(NotificationResponse response) {
    // Handle notification tap
    LogsUtils.debug("Notification tapped: ${response.payload}", name: "FirebaseService");
  }

  /// Subscribe to FCM topic
  Future<void> subscribeTopic({required String topic}) async {
    try {
      // Don't resubscribe to already subscribed topics
      if (_subscribedTopics.contains(topic)) {
        return;
      }

      String flavour = !(ApiConst.baseUrl.contains("stage")) ? "prod" : "stag";
      String topicName = flavour == "prod" ? topic : "${flavour}_$topic";

      await FirebaseMessaging.instance.subscribeToTopic(topicName);
      _subscribedTopics.add(topic);

      LogsUtils.debug("Subscribed to topic: $topicName", name: "FirebaseService");
    } catch (e) {
      LogsUtils.error(
        "Error subscribing to topic $topic: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }

  /// Unsubscribe from FCM topics
  Future<void> unSubscribeNotification({required String playerId}) async {
    try {
      String flavour = !(ApiConst.baseUrl.contains("stage")) ? "prod" : "stag";

      // Unsubscribe from player topic
      String playerTopic = flavour == "prod" ? playerId : "${flavour}_$playerId";
      await FirebaseMessaging.instance.unsubscribeFromTopic(playerTopic);
      _subscribedTopics.remove(playerId);

      // Unsubscribe from all topic
      String allTopic = flavour == "prod" ? "all" : "${flavour}_all";
      await FirebaseMessaging.instance.unsubscribeFromTopic(allTopic);
      _subscribedTopics.remove("all");

      LogsUtils.debug(
        "Unsubscribed from topics: $playerTopic, $allTopic",
        name: "FirebaseService",
      );
    } catch (e) {
      LogsUtils.error(
        "Error unsubscribing from topics: ${e.toString()}",
        name: "FirebaseService",
      );
    }
  }
}
