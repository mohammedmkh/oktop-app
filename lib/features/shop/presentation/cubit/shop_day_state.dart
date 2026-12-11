import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';

class ShopDayState {}

final class ShopDayLoadingState extends ShopDayState {}

final class ShopDaySuccessState extends ShopDayState {
  ShopDaySuccessState({required this.day});

  final ShopDay day;
}

final class ShopDayFailureState extends ShopDayState {
  ShopDayFailureState({required this.code});

  /// `NETWORK_ERROR` and the like: the screen says it needs the internet.
  final String code;
}
