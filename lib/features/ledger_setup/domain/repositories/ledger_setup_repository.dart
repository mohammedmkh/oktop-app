import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';

abstract class LedgerSetupRepository {
  /// Is the ledger set up? Read from the phone, so it works offline.
  Future<LedgerGate> gate();

  /// The one-time setup (needs internet), then the ledger and its columns are pulled to the phone.
  /// Failure codes: `LEDGER_COLUMN_INVALID`, `NETWORK_ERROR`... An already configured ledger (`LEDGER_LOCKED`,
  /// e.g. set up from another phone) is not a failure: the phone just catches up.
  Future<Either<Failure, void>> setup(SetupDraft draft);
}
