import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';

abstract class AuthRepository {
  /// Signs in on this phone (needs internet). Failure codes: `INVALID_CREDENTIALS`, `TENANT_SUSPENDED`,
  /// `LIMIT_EXCEEDED` (too many phones), `DEVICE_REVOKED`, `TENANT_SELECTION_REQUIRED`, `NETWORK_ERROR`...
  Future<Either<Failure, void>> login(
      {required String email, required String password});

  /// Signs out. Refused with `UNSENT_DATA` while facts made on the phone have not reached the server: signing out
  /// erases the phone's data, so those would be lost.
  Future<Either<Failure, void>> logout();

  /// Is there a saved session? (works offline)
  Future<bool> hasSession();
}
