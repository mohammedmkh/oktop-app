import 'dart:io';

import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_remote_data_source.dart';
import 'package:oktop_app/features/capture/data/repositories/capture_pages_repository_impl.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/review_cubit.dart';
import 'package:path_provider/path_provider.dart';

void initCaptureDependencies() {
  getIt.registerLazySingleton(() => CaptureRemoteDataSource(getIt()));

  getIt.registerLazySingleton<CapturePagesRepository>(
    () => CapturePagesRepositoryImpl(
      networkInfo: getIt(),
      remote: getIt(),
      db: getIt<AppDatabase>(),
      outbox: getIt(),
      applier: getIt(),
      state: getIt(),
      limit: getIt(),
      pagesDir: () async => Directory(
          '${(await getApplicationDocumentsDirectory()).path}/capture_pages'),
    ),
  );

  getIt.registerLazySingleton(() => PickPhotoUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SendPageUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => SendWaitingPagesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => DiscardPageUseCase(repository: getIt()));
  getIt
      .registerLazySingleton(() => WatchDailyPagesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => WatchPagesUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => LoadResultUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => RetryPageUseCase(repository: getIt()));
  getIt.registerLazySingleton(
      () => GetReviewContextUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => SavePageUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => UndoPageUseCase(repository: getIt()));

  getIt.registerFactory(() => CaptureCubit(
        pickPhotoUseCase: getIt(),
        sendPageUseCase: getIt(),
      ));
  getIt.registerFactory(() => CapturesCubit(
        watchPagesUseCase: getIt(),
        watchDailyPagesUseCase: getIt(),
        sendWaitingPagesUseCase: getIt(),
        retryPageUseCase: getIt(),
        discardPageUseCase: getIt(),
        undoPageUseCase: getIt(),
      ));
  getIt.registerFactory(() => ReviewCubit(
        loadResultUseCase: getIt(),
        getReviewContextUseCase: getIt(),
        savePageUseCase: getIt(),
        findContactsUseCase: getIt(),
      ));
}
