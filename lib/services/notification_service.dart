import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/task_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );
  }

  Future<void> scheduleTaskReminder(Task task) async {
    if (task.dueDate == null) return;
    
    final now = DateTime.now();
    final baseId = task.id.hashCode.abs();
    
    // Milestones: 1 day, 12 hours, 3 hours before
    final milestones = {
      1: task.dueDate!.subtract(const Duration(days: 1)),    // ID: baseId + 1
      12: task.dueDate!.subtract(const Duration(hours: 12)), // ID: baseId + 12
      3: task.dueDate!.subtract(const Duration(hours: 3)),   // ID: baseId + 3
    };

    for (var entry in milestones.entries) {
      final hoursBefore = entry.key;
      final scheduleTime = entry.value;

      // Only schedule if it's in the future
      if (scheduleTime.isAfter(now)) {
        await _notificationsPlugin.zonedSchedule(
          baseId + hoursBefore,
          'Task Reminder (${hoursBefore}h to go)',
          'Your task "${task.title}" is due in $hoursBefore hours!',
          tz.TZDateTime.from(scheduleTime, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'task_milestone_reminders',
              'Task Milestone Reminders',
              channelDescription: 'Notifications for milestone alerts',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }

    // Also schedule the final due date reminder
    if (task.dueDate!.isAfter(now)) {
      await _notificationsPlugin.zonedSchedule(
        baseId,
        'Task Deadline',
        'Your task "${task.title}" is due now!',
        tz.TZDateTime.from(task.dueDate!, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_deadlines',
            'Task Deadlines',
            channelDescription: 'Notifications for exact task deadlines',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> cancelTaskReminder(Task task) async {
    final baseId = task.id.hashCode.abs();
    await _notificationsPlugin.cancel(baseId);      // Original/Final
    await _notificationsPlugin.cancel(baseId + 1);  // 1d
    await _notificationsPlugin.cancel(baseId + 12); // 12h
    await _notificationsPlugin.cancel(baseId + 3);  // 3h
  }
}
