/// An amount of money in one currency, in that currency's smallest unit.
class CurrencyAmount {
  const CurrencyAmount(
      {required this.currency, required this.exponent, required this.amount});

  final String currency;

  /// Decimals of [currency] (2 for ILS, 3 for JOD).
  final int exponent;
  final int amount;
}

/// A customer with what they owe, one balance per currency. The balances come with the customer from the server (they
/// include entries older than the phone's window), plus what the phone recorded and has not sent yet: they are never
/// added up from the entries on the phone.
class CustomerItem {
  const CustomerItem({
    required this.id,
    required this.name,
    required this.phone,
    required this.balances,
    required this.lastEntryAt,
    this.kind = 'customer',
  });

  final String id;
  final String name;
  final String phone;

  /// `customer` or `trader` (a supplier). On a trader the balance is what the vendor owes him.
  final String kind;

  bool get isTrader => kind == 'trader';

  /// Debts minus repayments per currency, only the ones that are not zero, the business's default currency first.
  /// Positive: the customer owes. Negative: a credit.
  final List<CurrencyAmount> balances;

  /// ISO time of the last entry; `null` = none yet.
  final String? lastEntryAt;

  /// What the customer owes, per currency (the positive balances).
  List<CurrencyAmount> get owed => [
        for (final b in balances)
          if (b.amount > 0) b
      ];

  CustomerStanding get standing => balances.any((b) => b.amount > 0)
      ? CustomerStanding.owes
      : balances.any((b) => b.amount < 0)
          ? CustomerStanding.credit
          : CustomerStanding.settled;
}

enum CustomerStanding { owes, settled, credit }
