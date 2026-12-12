import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/logic/gather_notices.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';

void main() {
  test('each happening is listed once, and a later end date is a renewal', () {
    final now = DateTime(2026, 12, 12, 10);
    List<AppNotice> gather(List<AppNotice> stored, SubscriptionAccess access) =>
        gatherNotices(
          stored: stored,
          reminders: [
            Reminder(
                contactId: 'c',
                name: 'محمود',
                phone: '',
                day: DateTime(2026, 12, 12),
                owed: const [
                  CurrencyAmount(currency: 'ILS', exponent: 2, amount: 500)
                ]),
          ],
          minuteOfDay: 9 * 60,
          access: access,
          rejected: const [],
          now: now,
        );

    final stopped = gather(
        const [],
        SubscriptionAccess(
            stage: SubscriptionStage.ended, endsAt: DateTime(2026, 12, 10)));
    expect(stopped.map((n) => n.kind),
        [NoticeKind.collect, NoticeKind.subStopped]);

    final renewed =
        gather(stopped, SubscriptionAccess(endsAt: DateTime(2027, 7, 1)));
    expect(renewed.map((n) => n.kind), [
      NoticeKind.subRenewed,
      NoticeKind.collect,
      NoticeKind.subStopped,
    ]);
    expect(gather(renewed, SubscriptionAccess(endsAt: DateTime(2027, 7, 1))),
        hasLength(3));
  });
}
