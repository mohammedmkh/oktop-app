import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/ledger_setup/data/datasources/ledger_setup_remote_data_source.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/repositories/ledger_setup_repository.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class LedgerSetupRepositoryImpl extends LedgerSetupRepository {
  LedgerSetupRepositoryImpl({
    required this.networkInfo,
    required this.remote,
    required this.sync,
    required this.db,
  });

  final NetworkInfo networkInfo;
  final LedgerSetupRemoteDataSource remote;
  final SyncRepository sync;
  final AppDatabase db;

  @override
  Future<LedgerGate> gate() async {
    final ledger = await (db.select(db.ledgers)..limit(1)).getSingleOrNull();
    if (ledger == null) return LedgerGate.unknown;
    return ledger.configured ? LedgerGate.ready : LedgerGate.needsSetup;
  }

  @override
  Future<Either<Failure, void>> setup(SetupDraft draft) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await remote.setup(draft);
    } on ServerException catch (e) {
      // already set up (another phone, or our own answer got lost): nothing to send, just catch up
      if (e.errorModel.code != 'LEDGER_LOCKED') {
        return Left(e.errorModel.toFailure());
      }
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
    // the ledger and its columns reach the phone through the ordinary pull
    final synced = await sync.sync();
    if (synced.isLeft()) return synced;
    return await gate() == LedgerGate.ready
        ? const Right(null)
        : Left(Failure(
            code: 'UNKNOWN', errMessage: 'ledger not configured after setup'));
  }
}
