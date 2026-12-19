
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  Future<void> initialize(BuildContext context) async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus ==
          AuthorizationStatus.denied) {
        debugPrint('Notification permission denied');
        return;
      }

      final token = await _messaging.getToken(
        vapidKey: kIsWeb
            ? 'BLcbHtdZ2sfNWanHrBqSmb9kqpqCsvwNA85N3hc5GDIenDU5QV1Idh8JFhznMKtjRliuT_Fgm5G7Kp9uBUDZbGc'
            : null,
      );

      debugPrint('FCM TOKEN: $token');

      FirebaseMessaging.onMessage.listen((message) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message.notification?.body ??
                  'Discover your random recipe today!',
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      });
    } catch (e) {
      debugPrint('Notification error: $e');
    }
  }
}
