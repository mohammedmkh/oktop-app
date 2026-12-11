import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/shop/domain/usecases/shop_usecases.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_state.dart';

/// The shop's day for the sales and stock screens; read online, again on every pull to refresh.
class ShopDayCubit extends Cubit<ShopDayState> {
  ShopDayCubit({required this.getShopDayUseCase})
      : super(ShopDayLoadingState());

  final GetShopDayUseCase getShopDayUseCase;

  Future<void> load() async {
    emit(ShopDayLoadingState());
    final result = await getShopDayUseCase();
    if (isClosed) return;
    result.fold(
      (f) => emit(ShopDayFailureState(code: f.code)),
      (day) => emit(ShopDaySuccessState(day: day)),
    );
  }
}
