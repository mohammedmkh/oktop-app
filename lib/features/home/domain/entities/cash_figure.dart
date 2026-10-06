/// The cash of one currency, in minor units: what came in, what went out and what is left.
class CashFigure {
  const CashFigure({
    required this.currency,
    required this.exponent,
    required this.balance,
    required this.income,
    required this.expense,
  });

  final String currency;
  final int exponent;

  /// `opening + income + repayments − expenses` as the server counted it, plus the entries still waiting to be sent.
  final int balance;

  /// Cash income and repayments received.
  final int income;
  final int expense;
}
