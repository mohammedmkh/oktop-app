/// The extended notebook's day, read from the shop's books (Z210). Money in minor units of the business's currency.
class ShopDay {
  const ShopDay({
    required this.todaySales,
    required this.todayOrders,
    required this.yesterdaySales,
    required this.salesChange,
    required this.profitToday,
    required this.week,
    required this.topProducts,
    required this.products,
    required this.lowStock,
  });

  final int todaySales;
  final int todayOrders;
  final int yesterdaySales;

  /// Whole percent against yesterday; null when yesterday had nothing.
  final int? salesChange;

  /// null when a sold item has no known cost.
  final int? profitToday;

  /// The last seven days, oldest first: (date `YYYY-MM-DD`, sales).
  final List<(String, int)> week;

  /// The best sellers of the week: (name, sales).
  final List<(String, int)> topProducts;
  final int products;

  /// Items at or under their minimum: (name, quantity, minimum).
  final List<(String, String, String)> lowStock;
}

/// Which bottom menu the extended notebook shows (Z210); the simple notebook has one menu and no choice.
enum ShopLayout { withStock, withoutStock }
