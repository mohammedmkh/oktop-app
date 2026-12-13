import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';

abstract class AuthRepository {
  /// Signs in on this phone (needs internet). Failure codes: `INVALID_CREDENTIALS`, `TENANT_SUSPENDED`,
  /// `LIMIT_EXCEEDED` (too many phones), `DEVICE_REVOKED`, `TENANT_SELECTION_REQUIRED`, `NETWORK_ERROR`,
  /// `OTHER_BUSINESS_UNSENT` (another business's unsent facts are on this phone; `extensions.business` names it)...
  Future<Either<Failure, void>> login(
      {required String email, required String password});

  /// Changes the password; the first thing to do after the operator made or reset it. Needs internet.
  Future<Either<Failure, void>> changePassword(
      {required String current, required String next});

  /// Must the person change the password before anything else? (works offline)
  Future<bool> mustChangePassword();

  /// Signs out, offline too. The notebook stays on the phone for the next sign-in to the same business (Z228).
  /// With [erase] the phone's data goes too: refused with `UNSENT_DATA` while facts made on it have not reached the
  /// server, as those would be lost.
  Future<Either<Failure, void>> logout({bool erase = false});

  /// Is there a saved session? (works offline)
  Future<bool> hasSession();
}
