import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';
import 'package:oktop_app/features/backup/domain/usecases/export_backup_usecase.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_cubit.dart';

void initBackupDependencies() {
  getIt.registerLazySingleton<BackupRepository>(
      () => BackupRepositoryImpl(
      db: getIt(), state: getIt(), api: getIt(), networkInfo: getIt()));
  getIt.registerLazySingleton(() => ExportBackupUseCase(repository: getIt()));
  getIt.registerFactory(() => BackupCubit(exportBackupUseCase: getIt()));
}
