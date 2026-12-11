import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/features/shop/data/models/shop_day_model.dart';

/// The shop's day, read online (it lives in the books, not on the phone). Throws `ServerException`.
class ShopRemoteDataSource {
  ShopRemoteDataSource(this._api);

  final ApiConsumer _api;

  Future<ShopDayModel> today() async => ShopDayModel.fromJson(
      Map<String, dynamic>.from(await _api.get(EndPoints.booksToday) as Map));
}
