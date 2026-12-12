import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

/// Two notifications on the phone, so the vendor hears of the end with the app closed and no internet: some days before,
/// and on the day.
class ScheduleSubscriptionNoticesUseCase {
  ScheduleSubscriptionNoticesUseCase({required this.scheduler});

  final ReminderScheduler scheduler;

  static const _soon = 'subscription_soon';
  static const _today = 'subscription_today';
  static const _hour = 10;

  Future<void> call({
    required DateTime? endsAt,
    required String title,
    required String soonBody,
    required String todayBody,
  }) async {
    await scheduler.cancel(_soon);
    await scheduler.cancel(_today);
    if (endsAt == null) return;
    final day = DateTime(endsAt.year, endsAt.month, endsAt.day, _hour);
    final soon = DateTime(endsAt.year, endsAt.month,
        endsAt.day - SubscriptionAccess.warnDays, _hour);
    final now = DateTime.now();
    if (!day.isAfter(now)) return;
    await scheduler.requestPermission();
    if (soon.isAfter(now)) {
      await scheduler.schedule(
          key: _soon, title: title, body: soonBody, when: soon);
    }
    await scheduler.schedule(
        key: _today, title: title, body: todayBody, when: day);
  }
}
