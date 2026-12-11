import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';

class ShopDayModel extends ShopDay {
  const ShopDayModel({
    required super.todaySales,
    required super.todayOrders,
    required super.yesterdaySales,
    required super.salesChange,
    required super.profitToday,
    required super.week,
    required super.topProducts,
    required super.products,
    required super.lowStock,
  });

  /// `GET /v1/app/books/today`.
  factory ShopDayModel.fromJson(Map<String, dynamic> json) {
    final d = Map<String, dynamic>.from(json['dashboard'] as Map);
    final today = Map<String, dynamic>.from(d['today'] as Map);
    final yesterday = Map<String, dynamic>.from(d['yesterday'] as Map);
    final change = d['change'] is Map ? (d['change'] as Map)['netSales'] : null;
    String name(Object? v) =>
        v is Map ? '${v['ar'] ?? v.values.first}' : '${v ?? ''}';
    return ShopDayModel(
      todaySales: (today['netSales'] as num).toInt(),
      todayOrders: (today['orders'] as num).toInt(),
      yesterdaySales: (yesterday['netSales'] as num).toInt(),
      salesChange: change is num ? change.round() : null,
      profitToday: (json['profitToday'] as num?)?.toInt(),
      week: [
        for (final w in (d['last7Days'] as List? ?? const []))
          ('${(w as Map)['date']}', (w['netSales'] as num).toInt()),
      ],
      topProducts: [
        for (final p in (d['topProducts'] as List? ?? const []))
          (
            name((p as Map)['name'] ?? p['productName']),
            (p['netSales'] as num).toInt()
          ),
      ],
      products: (json['products'] as num).toInt(),
      lowStock: [
        for (final l in (json['lowStock'] as List? ?? const []))
          ('${(l as Map)['name']}', '${l['quantity']}', '${l['minQuantity']}'),
      ],
    );
  }
}
