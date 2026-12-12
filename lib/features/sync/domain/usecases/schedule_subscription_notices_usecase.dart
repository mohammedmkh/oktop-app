import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

/// Notifications on the phone, so the vendor hears of the end with the app closed and no internet: some days before, on
/// the day, and when recording stops. A phone that learns of the end after that hour is told a minute later, once; one
/// that learns of a renewal says so.
/// A renewal is only known after a sync: nothing is pushed to the phone.
class ScheduleSubscriptionNoticesUseCase {
  ScheduleSubscriptionNoticesUseCase(
      {required this.scheduler, required this.cache});

  final ReminderScheduler scheduler;
  final CacheHelper cache;

  static const _soon = 'subscription_soon';
  static const _today = 'subscription_today';
  static const _now = 'subscription_now';
  static const _stopped = 'subscription_stopped';
  static const _renewed = 'subscription_renewed';
  static const _told = 'subscription_told';
  static const _hour = 10;

  Future<void> call({
    required DateTime? endsAt,
    required String title,
    required String soonBody,
    required String todayBody,
    required DateTime? writeUntil,
    required String stoppedBody,
    required String renewedBody,

    /// What the home line says now; null when there is nothing to warn of.
    String? nowBody,
    String? nowMark,
  }) async {
    await scheduler.cancel(_soon);
    await scheduler.cancel(_today);
    await scheduler.cancel(_stopped);
    if (nowBody == null) await scheduler.cancel(_now);
    if (endsAt == null) return;
    final day = DateTime(endsAt.year, endsAt.month, endsAt.day, _hour);
    final soon = DateTime(endsAt.year, endsAt.month,
        endsAt.day - SubscriptionAccess.warnDays, _hour);
    final now = DateTime.now();
    // told of an end before, and now a later one with nothing to warn of: it was renewed
    final told = DateTime.tryParse(
        (cache.getDataString(key: _told) ?? '').split('|').first);
    if (nowBody == null && told != null && endsAt.isAfter(told)) {
      await scheduler.requestPermission();
      await scheduler.schedule(
          key: _renewed,
          title: title,
          body: renewedBody,
          when: now.add(const Duration(minutes: 1)));
      await cache.saveData(key: _told, value: '');
    }
    // the morning after the last day of recording
    if (writeUntil != null) {
      final stop = DateTime(
          writeUntil.year, writeUntil.month, writeUntil.day + 1, _hour);
      if (stop.isAfter(now)) {
        await scheduler.requestPermission();
        await scheduler.schedule(
            key: _stopped, title: title, body: stoppedBody, when: stop);
      }
    }
    // the hour of the first notice already passed: say it now, once for this end date and stage
    final mark = '${endsAt.toIso8601String()}|$nowMark';
    if (nowBody != null &&
        !soon.isAfter(now) &&
        cache.getDataString(key: _told) != mark) {
      await scheduler.requestPermission();
      await scheduler.schedule(
          key: _now,
          title: title,
          body: nowBody,
          when: now.add(const Duration(minutes: 1)));
      await cache.saveData(key: _told, value: mark);
    }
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
