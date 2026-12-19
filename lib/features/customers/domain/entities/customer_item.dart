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
    this.monthTaken = 0,
    this.monthLimit = 0,
    this.limitCurrency = '',
    this.limitExponent = 2,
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

  /// What the customer took on credit this calendar month, in the business currency, and the monthly limit the vendor
  /// set (0 = none); minor units. A warning only: nothing is ever refused because of it.
  final int monthTaken;
  final int monthLimit;
  final String limitCurrency;
  final int limitExponent;

  /// How much of the monthly limit the customer used (1.0 = all of it, and it stays 1.0 above); `null` when there is no
  /// limit, nothing taken this month, or this is a trader.
  double? get limitUsed => isTrader || monthLimit <= 0 || monthTaken <= 0
      ? null
      : (monthTaken / monthLimit).clamp(0.0, 1.0);

  /// Whole percent of the limit used, shown as it is: above the limit it reads over 100.
  int get limitPercent =>
      monthLimit <= 0 ? 0 : (monthTaken * 100 / monthLimit).floor();

  DebtLimitLevel get limitLevel =>
      monthLimit <= 0 || monthTaken <= 0 || isTrader
          ? DebtLimitLevel.none
          : monthTaken >= monthLimit
              ? DebtLimitLevel.reached
              : monthTaken * 5 >= monthLimit * 4
                  ? DebtLimitLevel.near
                  : DebtLimitLevel.ok;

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

/// Where a customer stands against the monthly debt limit: green below 80%, amber from 80%, red at 100% and above.
enum DebtLimitLevel { none, ok, near, reached }
