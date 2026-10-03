/// One recorded entry as the list shows it. Money is in minor units of [currency].
class EntryItem {
  const EntryItem({
    required this.id,
    required this.businessDate,
    required this.name,
    required this.amount,
    required this.currency,
    required this.status,
    required this.isDuplicateSuspected,
  });

  final String id;

  /// `YYYY-MM-DD`
  final String businessDate;

  /// The customer or payer; empty when none was written.
  final String name;
  final int amount;
  final String currency;

  /// `unverified`, `confirmed` or `debt` (voided entries are not listed).
  final String status;
  final bool isDuplicateSuspected;
}
