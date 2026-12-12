import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Local notifications (`flutter_local_notifications`). The time is approximate (the phone may show it a little late to
/// save battery), so no exact-alarm permission is needed.
class LocalNotificationsScheduler extends ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _ready = false;

  /// The white mark in `res/drawable-*` (kept by `res/raw/keep.xml`).
  static const _icon = 'ic_stat_zadah';

  static AndroidNotificationDetails _details(String body) =>
      AndroidNotificationDetails(
        'debt_reminders',
        'تحصيل الديون',
        channelDescription: 'تذكير بتحصيل دين من عميل في اليوم الذي اخترته',
        importance: Importance.high,
        priority: Priority.high,
        icon: _icon,
        color: AppColors.brand,
        // the whole text, not one cut line
        styleInformation: BigTextStyleInformation(body),
      );

  @override
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // an unknown zone: a day-level reminder is still close enough
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings(_icon)),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// A stable number for a customer id (the plugin wants an int).
  static int idOf(String key) {
    var h = 0;
    for (final c in key.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h;
  }

  @override
  Future<void> schedule({
    required String key,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      id: idOf(key),
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: NotificationDetails(android: _details(body)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(String key) async {
    await init();
    await _plugin.cancel(id: idOf(key));
  }
}
