import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/core/models/task_model.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _defaultReminderHour = 9;
  static const _reminderLead = Duration(minutes: 30);

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'tasks_channel',
      'Task Reminders',
      channelDescription: 'Reminders for your tasks',
      importance: Importance.max,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> schedule(TaskModel task) => _guard(() async {
    final id = task.id;
    if (id == null) return;
    await _plugin.cancel(id: id);

    final isDeadline = task.startAt == null;
    final base = task.startAt ?? task.endAt;
    if (task.isCompleted || base == null) return;

    final baseHasTime = isDeadline ? task.endHasTime : task.startHasTime;
    final now = DateTime.now();

    DateTime fireAt;
    bool isEarly = false;

    if (baseHasTime) {
      fireAt = base.subtract(_reminderLead);
      isEarly = true;
      if (!fireAt.isAfter(now) && base.isAfter(now)) {
        fireAt = base;
        isEarly = false;
      }
    } else {
      fireAt = DateTime(base.year, base.month, base.day, _defaultReminderHour);
    }

    if (!fireAt.isAfter(now)) return;

    final when = tz.TZDateTime.from(fireAt, tz.local);

    final String defaultBody;
    if (isEarly) {
      defaultBody = isDeadline
          ? 'Your task is due in 30 minutes'
          : 'Your task starts in 30 minutes';
    } else {
      defaultBody = isDeadline
          ? 'Your task is due now'
          : "It's time for your task";
    }

    final body = task.hasDescription ? task.description! : defaultBody;

    Future<void> zoned(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: id,
      title: task.title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: mode,
    );

    try {
      await zoned(AndroidScheduleMode.exactAllowWhileIdle);
    } catch (_) {
      await zoned(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  });

  Future<void> cancel(int id) => _guard(() => _plugin.cancel(id: id));

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}
