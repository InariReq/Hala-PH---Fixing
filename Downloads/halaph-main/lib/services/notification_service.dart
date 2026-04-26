import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:flutter_native_timezone/flutter_native_timezone.dart' as fntz;

// Lightweight, production-ready notification service using flutter_local_notifications
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    // Android & iOS initialization
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const IOSInitializationSettings iosSettings = IOSInitializationSettings();
    const InitializationSettings settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings, onSelectNotification: (payload) async {
      // No-op: handle tap on notification if needed
    });

    // Timezone setup
    tzdata.initializeTimeZones();
    final String timeZoneName = await fntz.FlutterNativeTimezone.getLocalTimezone();
    final location = tz.getLocation(timeZoneName);
    tz.setLocalLocation(location);
    _initialized = true;
  }

  static Future<void> scheduleDailyNotification({required int hour, required int minute, required String title, required String body}) async {
    if (!_initialized) {
      await initialize();
    }

    final tzDateTime = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, tzDateTime.year, tzDateTime.month, tzDateTime.day, hour, minute);
    if (scheduledDate.isBefore(tzDateTime)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default',
      channelDescription: 'Daily plan reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const IOSNotificationDetails iosDetails = IOSNotificationDetails();
    final NotificationDetails platformDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.zonedSchedule(
      0,
      title,
      body,
      scheduledDate,
      platformDetails,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
