import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

void main() {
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
