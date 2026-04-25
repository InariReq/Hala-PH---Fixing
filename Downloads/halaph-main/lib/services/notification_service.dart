import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    final android = AndroidInitializationSettings('@mipmap/ic_launcher');
    final ios = IOSInitializationSettings();
    final settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  static Future<void> scheduleDailyNotification({required int hour, required int minute, required String title, required String body}) async {
    if (!_initialized) await initialize();
    final time = Time(hour, minute, 0);
    final androidDetails = AndroidNotificationDetails('daily_channel', 'Daily Reminders', channelDescription: 'Daily plan reminders', importance: Importance.max, priority: Priority.high);
    final iOSDetails = IOSNotificationDetails();
    final details = NotificationDetails(android: androidDetails, iOS: iOSDetails);
    await _plugin.showDailyAtTime(0, title, body, time, details);
  }
}
