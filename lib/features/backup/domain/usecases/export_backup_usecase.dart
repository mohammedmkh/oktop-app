import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';

class ExportBackupUseCase {
  ExportBackupUseCase({required this.repository});

  final BackupRepository repository;

  Future<Either<Failure, BackupResult>> call({
    bool phoneOnly = false,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) =>
      repository.exportBackup(
          phoneOnly: phoneOnly,
          onProgress: onProgress,
          cancelled: cancelled);
}
