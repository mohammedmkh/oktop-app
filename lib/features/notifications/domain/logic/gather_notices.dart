import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

/// The most the screen keeps; the oldest fall off.
const keptNotices = 100;

/// What became true since [stored] was written, added in front of it. The phone cannot run code when a notification
/// fires, so the list is built from what the phone knows when the app is open.
List<AppNotice> gatherNotices({
  required List<AppNotice> stored,
  required List<Reminder> reminders,
  required int minuteOfDay,
  required SubscriptionAccess access,
  required List<RejectedFact> rejected,
  required DateTime now,
}) {
  final known = {for (final n in stored) n.id};
  final added = <AppNotice>[];
  void add(String id, NoticeKind kind,
      [Map<String, String> data = const {}, DateTime? at]) {
    if (known.add(id)) {
      added.add(AppNotice(id: id, kind: kind, at: at ?? now, data: data));
    }
  }

  for (final r in reminders) {
    final due = DateTime(r.day.year, r.day.month, r.day.day, 0, minuteOfDay);
    if (due.isAfter(now) || r.owed.isEmpty) continue;
    add(
        'collect|${r.contactId}|${isoDay(r.day)}',
        NoticeKind.collect,
        {
          'contactId': r.contactId,
          'name': r.name,
          'amount': [
            for (final b in r.owed)
              Money.show(b.amount, exponent: b.exponent, currency: b.currency)
          ].join(' + '),
        },
        due);
  }

  final endsAt = access.endsAt;
  final end = endsAt?.toIso8601String() ?? '';
  final about = {'endsAt': end};
  switch (access.stage) {
    case SubscriptionStage.ending:
      access.daysLeft == 0
          ? add('today|$end', NoticeKind.subToday, about)
          : add('soon|$end', NoticeKind.subSoon,
              {...about, 'days': '${access.daysLeft}'});
    case SubscriptionStage.grace:
      add('grace|$end', NoticeKind.subGrace,
          {...about, 'until': access.writeUntil!.toIso8601String()});
    case SubscriptionStage.ended:
      add('stopped|$end', NoticeKind.subStopped, about);
    case SubscriptionStage.ok:
      // the last thing said was about an earlier end: it was renewed
      final last = stored.where((n) => n.isSubscription).firstOrNull;
      final before = DateTime.tryParse(last?.data['endsAt'] ?? '');
      if (endsAt != null &&
          before != null &&
          last!.kind != NoticeKind.subRenewed &&
          endsAt.isAfter(before)) {
        add('renewed|$end', NoticeKind.subRenewed, about);
      }
  }

  for (final f in rejected) {
    final amount = f.payload['amount'];
    final currency = f.payload['currency'] as String?;
    add('rejected|${f.payload['eventId'] ?? f.payload['id']}',
        NoticeKind.rejected, {
      'reason': f.reason,
      if (amount is int && currency != null)
        'amount': Money.show(amount,
            exponent: currency == 'JOD' ? 3 : 2, currency: currency),
      if (f.payload['businessDate'] is String)
        'date': f.payload['businessDate'] as String,
    });
  }

  return [...added, ...stored].take(keptNotices).toList();
}
