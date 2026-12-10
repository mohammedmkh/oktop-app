import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/home/data/repositories/cash_repository_impl.dart';
import 'package:oktop_app/features/home/domain/repositories/cash_repository.dart';
import 'package:oktop_app/features/home/domain/usecases/watch_cash_usecase.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';

void initHomeDependencies() {
  // 1. Repository: the cash comes from the server's figures plus what the phone recorded since
  getIt.registerLazySingleton<CashRepository>(
    () => CashRepositoryImpl(db: getIt(), state: getIt(), currencies: getIt()),
  );

  // 2. Use Cases
  getIt.registerLazySingleton(() => WatchCashUseCase(repository: getIt()));

  // 3. Cubit
  getIt.registerFactory(() => CashBookCubit(
        watchCashUseCase: getIt(),
        watchEntriesUseCase: getIt(),
        watchCaptureEnabledUseCase: getIt(),
        watchCustomersUseCase: getIt(),
      ));
}
