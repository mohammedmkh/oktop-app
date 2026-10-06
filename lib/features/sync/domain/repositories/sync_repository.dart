import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';

abstract class SyncRepository {
  /// Brings the phone up to date with the server: the first snapshot when there is none yet, otherwise the changes
  /// since the last one. Safe to call at any time and to repeat.
  Future<Either<Failure, void>> sync();

  /// Is photo reading on for this business? Kept current; the operator can switch it off for everyone, and the answer of
  /// every sync carries it. `true` until the server says otherwise.
  Stream<bool> watchCaptureEnabled();

  /// Facts made on the phone that the server has not accepted yet.
  Future<int> pendingCount();

  /// When the last successful sync finished; `null` = never.
  Future<DateTime?> lastSyncAt();
}
