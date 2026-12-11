import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';

class ExportBackupUseCase {
  ExportBackupUseCase({required this.repository});

  final BackupRepository repository;

  Future<Either<Failure, String>> call() => repository.exportBackup();
}
