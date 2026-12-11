import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';

abstract class BackupRepository {
  /// Writes the backup file of everything on the phone. Right = the file's path, ready to share.
  Future<Either<Failure, String>> exportBackup();
}
