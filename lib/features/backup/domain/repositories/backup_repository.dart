import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';

abstract class BackupRepository {
  /// Writes the backup file, ready to share: every entry, read from the server page by page, or ([phoneOnly]) only what
  /// is on the phone. [cancelled] is asked between pages; a cancelled export ends with the code `CANCELLED`.
  Future<Either<Failure, BackupResult>> exportBackup({
    bool phoneOnly = false,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  });
}
