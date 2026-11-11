import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../network/dio_client.dart';
import '../../routes/app_routes.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Handling FCM background message: ${message.messageId}');
}

class FcmService extends GetxService {
  static FcmService get to => Get.find<FcmService>();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final AndroidNotificationChannel _channel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for critical match and offer push notifications.',
    importance: Importance.high,
    sound: RawResourceAndroidNotificationSound('shopify_chaching'),
    playSound: true,
  );

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  Future<FcmService> init() async {
    try {
      await Firebase.initializeApp();

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      print('FCM Permission status: ${settings.authorizationStatus}');

      const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/launcher_icon');
      const initializationSettingsIOS = DarwinInitializationSettings();
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          _onNotificationTap(response.payload);
        },
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _fcmToken = await FirebaseMessaging.instance.getToken();
      print('FCM Device Token: $_fcmToken');
      if (_fcmToken != null) {
        syncFcmTokenWithBackend(_fcmToken!);
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        syncFcmTokenWithBackend(newToken);
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('FCM Foreground message received: ${message.notification?.title}');
        final notification = message.notification;

        if (notification != null) {
          final isAr = Get.locale?.languageCode == 'ar';
          String displayTitle = notification.title ?? '';
          String displayBody = notification.body ?? '';

          if (isAr) {
            if (displayTitle.contains('New Match Request')) {
              displayTitle = 'طلب تطابق جديد! 🤝';
            }
            if (displayBody.contains('wants to match and connect with you')) {
              displayBody = displayBody.replaceAll('wants to match and connect with you.', 'يرغب في التطابق والتوصل معك حول قطعة الغيار.');
            }
          }

          _localNotifications.show(
            notification.hashCode,
            displayTitle,
            displayBody,
            NotificationDetails(
              android: AndroidNotificationDetails(
                _channel.id,
                _channel.name,
                channelDescription: _channel.description,
                icon: '@mipmap/launcher_icon',
                importance: Importance.high,
                priority: Priority.high,
                sound: const RawResourceAndroidNotificationSound('shopify_chaching'),
                playSound: true,
              ),
              iOS: const DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
                sound: 'shopify_chaching.wav',
              ),
            ),
            payload: message.data.toString(),
          );
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('FCM Notification opened app from background: ${message.data}');
        Get.toNamed(AppRoutes.notifications);
      });
    } catch (e) {
      print('FCM Service Initialization Notice: $e');
    }

    return this;
  }

  Future<void> syncFcmTokenWithBackend(String token) async {
    try {
      if (!Get.isRegistered<DioClient>()) return;
      final dioClient = Get.find<DioClient>();
      await dioClient.post('/users/fcm-token', data: {'fcmToken': token});
      print('FCM token synced successfully to NestJS backend.');
    } catch (e) {
      print('FCM token sync notice: $e');
    }
  }

  void _onNotificationTap(String? payload) {
    print('Notification tapped with payload: $payload');
    Get.toNamed(AppRoutes.notifications);
  }

  /// Triggers a local popup notification with Shopify "Cha-Ching" sound
  Future<void> showTestPopupNotification() async {
    final isAr = Get.locale?.languageCode == 'ar';
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      isAr ? '🔔 إشعار سبورجو (صوت Shopify)' : '🔔 Spurgo Alert (Shopify Sound)',
      isAr ? 'تم استلام استجابة جديدة لطلبك! 💰' : 'A new offer response has arrived! 💰',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/launcher_icon',
          importance: Importance.high,
          priority: Priority.high,
          sound: const RawResourceAndroidNotificationSound('shopify_chaching'),
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'shopify_chaching.wav',
        ),
      ),
      payload: 'test_shopify_sound',
    );
  }
}
