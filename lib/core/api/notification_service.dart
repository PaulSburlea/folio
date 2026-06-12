import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'folio_reading';
  static const _channelName = 'Reading Reminders';
  bool _canUseExactAlarm = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final deviceTz = DateTime.now().timeZoneName;
    final offset = DateTime.now().timeZoneOffset;
    final totalMinutes = offset.inMinutes;
    final sign = totalMinutes >= 0 ? '-' : '+';
    final hours = (totalMinutes.abs() ~/ 60).toString();

    final candidates = [
      deviceTz,
      if (deviceTz != 'Etc/GMT$sign$hours') 'Etc/GMT$sign$hours',
      'Etc/UTC',
    ];

    String? resolved;
    for (final name in candidates) {
      try {
        tz.setLocalLocation(tz.getLocation(name));
        resolved = name;
        break;
      } catch (_) {
        try {
          tz.setLocalLocation(tz.getLocation(name.toUpperCase()));
          resolved = name.toUpperCase();
          break;
        } catch (_) {}
      }
    }

    if (resolved == null) {
      for (final fallback in ['Europe/London', 'America/New_York']) {
        try {
          tz.setLocalLocation(tz.getLocation(fallback));
          resolved = fallback;
          break;
        } catch (_) {}
      }
    }

    debugPrint('[Notification] timezone resolved: ${tz.local.name} (candidates tried: $candidates, device: $deviceTz, offset: $offset)');

    const androidSettings = AndroidInitializationSettings('@drawable/ic_launcher_foreground');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();

      try {
        final exact = await android.requestExactAlarmsPermission();
        _canUseExactAlarm = exact == true;
      } catch (_) {
        _canUseExactAlarm = false;
      }
      debugPrint('[Notification] permissions requested (exact alarm: $_canUseExactAlarm)');
    }

    _initialized = true;
    debugPrint('[Notification] plugin initialized');
  }

  Future<void> showGoalComplete(int pagesRead) async {
    debugPrint('[Notification] showing goal complete: $pagesRead pages');
    try {
      await _plugin.show(
        id: 0,
        title: 'Goal Complete! 🎉',
        body: 'You read $pagesRead pages this session. Keep it up!',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
      debugPrint('[Notification] goal complete shown');
    } catch (e) {
      debugPrint('[Notification] showGoalComplete error: $e');
    }
  }

  Future<void> showDailyReminder(int streak) async {
    final body = streak > 0
        ? "You're on a $streak-day streak! Don't break it today."
        : 'Start your reading streak today!';
    debugPrint('[Notification] showing daily reminder, streak=$streak');

    try {
      await _plugin.show(
        id: 1,
        title: 'Time to Read 📖',
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
      );
      debugPrint('[Notification] daily reminder shown');
    } catch (e) {
      debugPrint('[Notification] showDailyReminder error: $e');
    }
  }

  Future<void> scheduleDailyReminder(int hour, int minute) async {
    debugPrint('[Notification] scheduleDailyReminder called: ${hour}h${minute}m');

    try {
      await _plugin.cancel(id: 1);
      debugPrint('[Notification] cancel(1) done');

      final now = tz.TZDateTime.now(tz.local);
      debugPrint('[Notification] now local: $now');

      var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
        debugPrint('[Notification] rescheduled to tomorrow: $scheduledDate');
      } else {
        debugPrint('[Notification] scheduled for today: $scheduledDate');
      }

      await _plugin.zonedSchedule(
        id: 1,
        title: 'Time to Read 📖',
        body: 'Your daily reading reminder!',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: _canUseExactAlarm
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('[Notification] zonedSchedule succeeded');
    } catch (e, stack) {
      debugPrint('[Notification] scheduleDailyReminder ERROR: $e');
      debugPrint('[Notification] stack: $stack');
    }
  }

  Future<void> cancelDailyReminder() async {
    debugPrint('[Notification] cancelDailyReminder called');
    try {
      await _plugin.cancel(id: 1);
      debugPrint('[Notification] cancelDailyReminder done');
    } catch (e) {
      debugPrint('[Notification] cancelDailyReminder error: $e');
    }
  }
}
