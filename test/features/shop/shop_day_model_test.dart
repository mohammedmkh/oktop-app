import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/shop/data/models/shop_day_model.dart';

void main() {
  test('reads the day the server sends (GET /v1/app/books/today)', () {
    final day = ShopDayModel.fromJson({
      'dashboard': {
        'today': {'date': '2026-12-11', 'netSales': 6000, 'orders': 2},
        'yesterday': {'date': '2026-12-10', 'netSales': 3000, 'orders': 1},
        'change': {'netSales': 100, 'orders': 100},
        'last7Days': [
          {'date': '2026-12-11', 'netSales': 6000, 'orders': 2},
        ],
        'topProducts': [
          {
            'name': {'ar': 'بضاعة'},
            'netSales': 6000
          },
        ],
      },
      'profitToday': null,
      'products': 0,
      'lowStock': [
        {'name': 'سكر', 'quantity': '1', 'minQuantity': '5'},
      ],
    });
    expect(day.todaySales, 6000);
    expect(day.salesChange, 100);
    expect(day.profitToday, isNull);
    expect(day.topProducts, [('بضاعة', 6000)]);
    expect(day.lowStock, [('سكر', '1', '5')]);
  });
}
