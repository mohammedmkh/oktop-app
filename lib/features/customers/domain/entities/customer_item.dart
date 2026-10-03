/// A customer of a debts ledger. The balance comes with the customer from the server (it includes entries older than
/// the phone's window): it is never added up from the entries on the phone.
class CustomerItem {
  const CustomerItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.balance,
    required this.currency,
    required this.exponent,
    required this.lastEntryAt,
  });

  final String id;
  final String name;
  final String phone;

  /// Debts minus repayments, in minor units of [currency]. Positive: the customer owes. Negative: a credit.
  final int balance;
  final String currency;
  final int exponent;

  /// ISO time of the last entry; `null` = none yet.
  final String? lastEntryAt;

  CustomerStanding get standing => balance > 0
      ? CustomerStanding.owes
      : balance < 0
          ? CustomerStanding.credit
          : CustomerStanding.settled;
}

enum CustomerStanding { owes, settled, credit }
