import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';

abstract class AuthRepository {
  /// Signs in on this phone (needs internet). Failure codes: `INVALID_CREDENTIALS`, `TENANT_SUSPENDED`,
  /// `LIMIT_EXCEEDED` (too many phones), `DEVICE_REVOKED`, `TENANT_SELECTION_REQUIRED`, `NETWORK_ERROR`...
  Future<Either<Failure, void>> login(
      {required String email, required String password});

  /// Changes the password; the first thing to do after the operator made or reset it. Needs internet.
  Future<Either<Failure, void>> changePassword({required String current, required String next});

  /// Must the person change the password before anything else? (works offline)
  Future<bool> mustChangePassword();

  /// Signs out. Refused with `UNSENT_DATA` while facts made on the phone have not reached the server: signing out
  /// erases the phone's data, so those would be lost.
  Future<Either<Failure, void>> logout();

  /// Is there a saved session? (works offline)
  Future<bool> hasSession();
}
