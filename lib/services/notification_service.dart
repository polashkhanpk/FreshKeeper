import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/food_item.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> initialize() async {
    try {
      await _plugin.initialize(const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher')));
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> scheduleFor(FoodItem item) async {
    try {
      await _plugin.cancel(_id(item.id));
    } catch (_) {}

    final expiryDay = DateTime(
        item.expiryDate.year, item.expiryDate.month, item.expiryDate.day, 9, 0);
    var targetDate = expiryDay.subtract(const Duration(days: 3));
    final now = DateTime.now();

    if (!targetDate.isAfter(now)) {
      final tomorrow9am = DateTime(now.year, now.month, now.day + 1, 9, 0);
      if (tomorrow9am.isBefore(expiryDay) && tomorrow9am.isAfter(now)) {
        targetDate = tomorrow9am;
      } else {
        return;
      }
    }

    try {
      await _plugin.zonedSchedule(
          _id(item.id),
          '${item.name} is expiring soon',
          'Use it soon to avoid waste.',
          tz.TZDateTime.from(targetDate, tz.local),
          const NotificationDetails(
              android: AndroidNotificationDetails(
                  'expiry_reminders', 'Expiry reminders',
                  channelDescription: 'Food expiry alerts',
                  importance: Importance.high,
                  priority: Priority.high)),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
    } catch (_) {
      // Ignored if notifications disabled on device or in test env
    }
  }

  Future<void> cancel(String itemId) async {
    try {
      await _plugin.cancel(_id(itemId));
    } catch (_) {}
  }
  int _id(String id) => id.hashCode & 0x7fffffff;
}
