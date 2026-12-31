import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/service_plan.dart';
import '../utils/date_utils.dart';

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'civora_task_reminders',
    'Civic Task Reminders',
    description: 'Reminders for upcoming government service deadlines and tasks.',
    importance: Importance.high,
  );

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(_channel);
      await androidImpl?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Gracefully ignore in unit tests or unsupported platforms.
    }
  }

  Future<void> showInstantReminder({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      await init();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'civora_task_reminders',
          'Civic Task Reminders',
          channelDescription:
              'Reminders for upcoming government service deadlines and tasks.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        details,
      );
    } catch (_) {
      // Ignore in test/unsupported environments.
    }
  }

  Future<void> schedulePlanReminder(
    ServicePlan plan, {
    int leadDays = 1,
  }) async {
    if (kIsWeb || plan.targetDate == null || plan.isArchived || plan.isComplete) {
      await cancelPlanReminder(plan.id);
      return;
    }

    try {
      await init();
      final target = plan.targetDate!;
      var notifyAt = DateTime(
        target.year,
        target.month,
        target.day,
        9,
        0,
      ).subtract(Duration(days: leadDays));

      final now = DateTime.now();
      if (notifyAt.isBefore(now)) {
        if (target.isBefore(DateTime(now.year, now.month, now.day))) {
          return;
        }
        notifyAt = now.add(const Duration(minutes: 1));
      }

      final tzDate = tz.TZDateTime.from(notifyAt, tz.local);
      final pendingCount =
          plan.steps.where((s) => !s.isCompleted).length;

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'civora_task_reminders',
          'Civic Task Reminders',
          channelDescription:
              'Reminders for upcoming government service deadlines and tasks.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      await _plugin.zonedSchedule(
        _notificationIdFor(plan.id),
        'Upcoming: ${plan.title}',
        '$pendingCount pending task(s) • Due ${formatShortDate(target)}',
        tzDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Ignore in test/unsupported environments.
    }
  }

  Future<void> cancelPlanReminder(String planId) async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(_notificationIdFor(planId));
    } catch (_) {
      // Ignore in test/unsupported environments.
    }
  }

  Future<void> syncAllReminders(
    List<ServicePlan> plans, {
    required bool enabled,
    required int leadDays,
  }) async {
    if (kIsWeb) return;
    try {
      if (!enabled) {
        await _plugin.cancelAll();
        return;
      }
      for (final plan in plans) {
        await schedulePlanReminder(plan, leadDays: leadDays);
      }
    } catch (_) {
      // Ignore in test/unsupported environments.
    }
  }

  int _notificationIdFor(String planId) => planId.hashCode & 0x7fffffff;
}
