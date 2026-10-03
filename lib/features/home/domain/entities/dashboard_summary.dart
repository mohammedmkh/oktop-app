/// The numbers of the home screen. Money is in the smallest unit of [currency] (see `Money`).
class DashboardSummary {
  const DashboardSummary({
    required this.todayTotal,
    required this.todayCount,
    required this.unconfirmedCount,
    required this.debtsTotal,
    required this.currency,
    required this.exponent,
  });

  final int todayTotal;
  final int todayCount;
  final int unconfirmedCount;
  final int debtsTotal;
  final String currency;
  final int exponent;
}
