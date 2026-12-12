import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/usecases/schedule_subscription_notices_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Scheduled extends Fake implements ReminderScheduler {
  final keys = <String>[];
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> cancel(String key) async {}
  @override
  Future<void> schedule(
          {required String key,
          required String title,
          required String body,
          required DateTime when}) async =>
      keys.add(key);
}

void main() {
  test('learning of the end after the hour of the notices tells once, at once',
      () async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper().init();
    final scheduler = Scheduled();
    final notices = ScheduleSubscriptionNoticesUseCase(
        scheduler: scheduler, cache: CacheHelper());
    final endsAt = DateTime.now();
    for (var i = 0; i < 2; i++) {
      await notices(
          endsAt: endsAt,
          title: 't',
          soonBody: 's',
          todayBody: 'd',
          writeUntil: null,
          stoppedBody: 'x',
          renewedBody: 'r',
          nowBody: 'n',
          nowMark: 'ending');
    }
    expect(scheduler.keys.where((k) => k == 'subscription_now'), hasLength(1));

    // then the phone learns of a renewal: said once
    for (var i = 0; i < 2; i++) {
      await notices(
          endsAt: endsAt.add(const Duration(days: 30)),
          writeUntil: null,
          title: 't',
          soonBody: 's',
          todayBody: 'd',
          stoppedBody: 'x',
          renewedBody: 'r');
    }
    expect(
        scheduler.keys.where((k) => k == 'subscription_renewed'), hasLength(1));
  });

  test(
      'warns in the last days, gives one more day after the end, then stops, offline too',
      () {
    final entitlements = {
      'readOnly': false,
      'endsAt': DateTime(2030, 1, 17, 12).toIso8601String(),
      'writeUntil': DateTime(2030, 1, 18, 23, 59, 59).toIso8601String(),
    };
    SubscriptionStage on(DateTime now) =>
        SubscriptionAccess.of(entitlements, now).stage;

    expect(on(DateTime(2030, 1, 13)), SubscriptionStage.ok);
    expect(on(DateTime(2030, 1, 14)), SubscriptionStage.ending);
    expect(
        SubscriptionAccess.of(entitlements, DateTime(2030, 1, 17, 8)).daysLeft,
        0);
    expect(on(DateTime(2030, 1, 18, 9)), SubscriptionStage.grace);
    expect(on(DateTime(2030, 1, 19)), SubscriptionStage.ended);
    // an older server sends no dates
    expect(SubscriptionAccess.of({'readOnly': true}, DateTime(2030)).blocked,
        isTrue);
  });
}
