/// How close the subscription is to its end, from the dates the last sync brought, so the phone knows offline too.
enum SubscriptionStage {
  ok,

  /// It ends within [SubscriptionAccess.warnDays] days.
  ending,

  /// It ended; entries are still recorded until [SubscriptionAccess.writeUntil].
  grace,

  /// Read only.
  ended,
}

class SubscriptionAccess {
  const SubscriptionAccess({
    this.stage = SubscriptionStage.ok,
    this.endsAt,
    this.writeUntil,
    this.daysLeft = 0,
  });

  /// The same days before the end the cashier starts warning.
  static const warnDays = 3;

  final SubscriptionStage stage;

  /// When the subscription ends, the server's days of grace included.
  final DateTime? endsAt;

  /// The last moment a new entry is accepted: the end of the day after [endsAt].
  final DateTime? writeUntil;

  /// Calendar days until [endsAt]; 0 = today. Only meaningful while [stage] is `ending`.
  final int daysLeft;

  bool get blocked => stage == SubscriptionStage.ended;

  /// [entitlements] is what the last sync stored. An older server sends no dates: its `readOnly` alone decides.
  factory SubscriptionAccess.of(Object? entitlements, DateTime now) {
    if (entitlements is! Map) return const SubscriptionAccess();
    final readOnly = entitlements['readOnly'] == true;
    DateTime? at(String key) =>
        DateTime.tryParse(entitlements[key] as String? ?? '')?.toLocal();
    final endsAt = at('endsAt');
    final writeUntil = at('writeUntil');
    if (endsAt == null || writeUntil == null) {
      return SubscriptionAccess(
          stage: readOnly ? SubscriptionStage.ended : SubscriptionStage.ok);
    }
    final here = now.toLocal();
    SubscriptionAccess found(SubscriptionStage stage, [int daysLeft = 0]) =>
        SubscriptionAccess(
            stage: stage,
            endsAt: endsAt,
            writeUntil: writeUntil,
            daysLeft: daysLeft);
    if (here.isAfter(writeUntil)) return found(SubscriptionStage.ended);
    // the server's word that it ended counts even when this phone's clock is behind
    if (readOnly || here.isAfter(endsAt)) return found(SubscriptionStage.grace);
    final days = DateTime.utc(endsAt.year, endsAt.month, endsAt.day)
        .difference(DateTime.utc(here.year, here.month, here.day))
        .inDays;
    return days <= warnDays
        ? found(SubscriptionStage.ending, days)
        : found(SubscriptionStage.ok);
  }
}
