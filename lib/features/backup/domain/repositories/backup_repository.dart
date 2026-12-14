import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';

abstract class BackupRepository {
  /// Writes the backup file, ready to share. It never needs the server: a phone that holds everything writes from
  /// itself; one that does not asks the server for the rest, and writes what it has when there is no answer.
  /// [cancelled] is asked between pages; a cancelled export ends with the code `CANCELLED`.
  Future<Either<Failure, BackupResult>> exportBackup({
    BackupFormat format = BackupFormat.excel,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  });
}
