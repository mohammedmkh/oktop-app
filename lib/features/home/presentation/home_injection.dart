import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/home/data/datasources/mock_dashboard_data_source.dart';
import 'package:oktop_app/features/home/data/repositories/dashboard_repository_impl.dart';
import 'package:oktop_app/features/home/domain/repositories/dashboard_repository.dart';
import 'package:oktop_app/features/home/domain/usecases/get_dashboard_usecase.dart';
import 'package:oktop_app/features/home/presentation/cubit/dashboard_cubit.dart';

void initHomeDependencies() {
  // 1. Data Sources (TEMPORARY mock, see MockDashboardDataSource)
  getIt.registerLazySingleton(() => MockDashboardDataSource());

  // 2. Repository
  getIt.registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(source: getIt()));

  // 3. Use Cases
  getIt.registerLazySingleton(() => GetDashboardUseCase(repository: getIt()));

  // 4. Cubit
  getIt.registerFactory(() => DashboardCubit(
        getDashboardUseCase: getIt(),
        getEntryFormContextUseCase: getIt(),
      ));
}
