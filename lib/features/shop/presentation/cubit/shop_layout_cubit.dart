import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/domain/usecases/shop_usecases.dart';

/// The bottom menu: null = the simple notebook (as before); otherwise the extended one, in the vendor's chosen layout.
class ShopLayoutCubit extends Cubit<ShopLayout?> {
  ShopLayoutCubit(
      {required this.getShopLayoutUseCase, required this.setShopLayoutUseCase})
      : super(null);

  final GetShopLayoutUseCase getShopLayoutUseCase;
  final SetShopLayoutUseCase setShopLayoutUseCase;

  /// Read again after every sync: the operator may have turned the extended notebook on or off.
  Future<void> load() async {
    final layout = await getShopLayoutUseCase();
    if (!isClosed) emit(layout);
  }

  Future<void> choose(ShopLayout layout) async {
    await setShopLayoutUseCase(layout);
    if (!isClosed) emit(layout);
  }
}
