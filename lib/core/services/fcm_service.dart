import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

      // Subscribe to topics for broadcast & new product announcements
      try {
        await FirebaseMessaging.instance.subscribeToTopic('all_users');
        await FirebaseMessaging.instance.subscribeToTopic('marketplace_products');
        print('✅ Subscribed to topics: all_users, marketplace_products');
      } catch (err) {
        print('Topic subscription note: $err');
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        syncFcmTokenWithBackend(newToken);
      });

      FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
        if (message != null) {
          _handleNavigationFromData(message.data);
        }
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('FCM Foreground message received: ${message.notification?.title}');
        final notification = message.notification;
        final data = message.data;

        final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
        String displayTitle = notification?.title ?? data['title'] ?? (isAr ? 'إشعار جديد' : 'New Notification');
        String displayBody = notification?.body ?? data['body'] ?? '';

        if (isAr) {
          if (displayTitle.contains('New Match Request')) {
            displayTitle = 'طلب تطابق جديد! 🤝';
          }
          if (displayBody.contains('wants to match and connect with you')) {
            displayBody = displayBody.replaceAll('wants to match and connect with you.', 'يرغب في التطابق والتوصل معك حول قطعة الغيار.');
          }
        }

        _localNotifications.show(
          notification?.hashCode ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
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
          payload: jsonEncode(data),
        );

        // Show immediate rich In-App Popup Dialog for new marketplace products
        if (data['type'] == 'marketplace_product' || data['itemId'] != null) {
          _showProductPopupDialog(
            title: displayTitle,
            body: displayBody,
            itemId: data['itemId']?.toString() ?? '',
            imageUrl: data['image']?.toString() ?? '',
            price: data['price']?.toString() ?? '',
          );
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('FCM Notification opened app from background: ${message.data}');
        _handleNavigationFromData(message.data);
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

  void _handleNavigationFromData(Map<String, dynamic> data) {
    if (data['type'] == 'marketplace_product' && data['itemId'] != null) {
      Get.toNamed(AppRoutes.marketplaceDetails, arguments: data['itemId'].toString());
      return;
    }
    Get.toNamed(AppRoutes.notifications);
  }

  void _onNotificationTap(String? payload) {
    print('Notification tapped with payload: $payload');
    if (payload != null && payload.isNotEmpty) {
      try {
        final decoded = jsonDecode(payload);
        if (decoded is Map<String, dynamic>) {
          _handleNavigationFromData(decoded);
          return;
        }
      } catch (_) {}
    }
    Get.toNamed(AppRoutes.notifications);
  }

  /// Displays a modern, prominent In-App Popup Dialog when a new piece is added
  void _showProductPopupDialog({
    required String title,
    required String body,
    required String itemId,
    required String imageUrl,
    required String price,
  }) {
    final isAr = (Get.locale?.languageCode ?? 'ar').startsWith('ar');

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 10,
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Header Badge & Close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_offer_rounded, size: 14, color: Color(0xFFFF7A00)),
                        const SizedBox(width: 4),
                        Text(
                          isAr ? 'سوق سبورجو • قطعة جديدة' : 'Spurgo Marketplace',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFFF7A00),
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Product Image (if available)
              if (imageUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    color: const Color(0xFF0F172A),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.directions_car_rounded, color: Colors.white54, size: 48),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Product Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),

              // Body description
              if (body.isNotEmpty)
                Text(
                  body,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),

              // Price badge if available
              if (price.isNotEmpty && price != '0') ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    isAr ? 'السعر: $price د.ل' : 'Price: $price LYD',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF059669),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        isAr ? 'إغلاق' : 'Close',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back(); // close dialog
                        if (itemId.isNotEmpty) {
                          Get.toNamed(AppRoutes.marketplaceDetails, arguments: itemId);
                        } else {
                          Get.toNamed(AppRoutes.marketplace);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.remove_red_eye_rounded, size: 16, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            isAr ? 'عرض القطعة' : 'View Piece',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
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
