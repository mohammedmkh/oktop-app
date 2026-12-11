import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:oktop_app/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:oktop_app/features/shop/domain/repositories/shop_repository.dart';
import 'package:oktop_app/features/shop/domain/usecases/shop_usecases.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_cubit.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_layout_cubit.dart';

void initShopDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton(() => ShopRemoteDataSource(getIt()));

  // 2. Repository
  getIt.registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl(
      networkInfo: getIt(), remote: getIt(), state: getIt()));

  // 3. Use Cases
  getIt.registerLazySingleton(() => GetShopDayUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => GetShopLayoutUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SetShopLayoutUseCase(repository: getIt()));

  // 4. Cubits
  getIt.registerFactory(() => ShopDayCubit(getShopDayUseCase: getIt()));
  getIt.registerFactory(() => ShopLayoutCubit(
      getShopLayoutUseCase: getIt(), setShopLayoutUseCase: getIt()));
}
