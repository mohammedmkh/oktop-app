import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:oktop_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:oktop_app/features/home/domain/repositories/home_repository.dart';
import 'package:oktop_app/features/home/domain/usecases/get_historical_periods_usecase.dart';
import 'package:oktop_app/features/home/presentation/cubit/home_cubit.dart';

void initHomeDependencies() {
  // 1. Data Sources
  getIt.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSource(firestore: FirebaseFirestore.instance),
  );

  // 2. Repository
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: getIt()),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(
    () => GetHistoricalPeriodsUseCase(repository: getIt()),
  );

  // 4. Cubit
  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(getHistoricalPeriodsUseCase: getIt()),
  );
}
