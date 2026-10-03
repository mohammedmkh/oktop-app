import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class SyncRepositoryImpl extends SyncRepository {
  SyncRepositoryImpl({
    required this.networkInfo,
    required this.remote,
    required this.applier,
    required this.state,
    required this.db,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NetworkInfo networkInfo;
  final SyncRemoteDataSource remote;
  final ChangesApplier applier;
  final SyncStateStore state;
  final AppDatabase db;
  final DateTime Function() _clock;

  static const _pageSize = 500;

  @override
  Future<Either<Failure, void>> sync() async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      if (await state.cursor == null) {
        await _bootstrap();
      } else {
        await _pull();
      }
      await state.markSynced(_clock());
      return const Right(null);
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      // a reply that is not what the contract promises: keep the data as it was and report
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  Future<void> _bootstrap() async {
    final data = await remote.bootstrap();
    await applier.apply(Map<String, dynamic>.from(data['changes'] as Map));
    await state.writeJson(SyncStateStore.tenantKey, data['tenant']);
    await state.writeJson(SyncStateStore.settingsKey, data['settings']);
    await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
    await state.writeJson(SyncStateStore.entitlementsKey, data['entitlements']);
    await state.write(SyncStateStore.localWindowDaysKey,
        '${(data['localWindowDays'] as num?)?.toInt() ?? SyncStateStore.defaultLocalWindowDays}');
    // last: a bootstrap that stopped halfway has no cursor, so it is simply done again
    await state.setCursor((data['cursor'] as num).toInt());
  }

  Future<void> _pull() async {
    var hasMore = true;
    while (hasMore) {
      final since = (await state.cursor)!;
      final data = await remote.pull(since: since, limit: _pageSize);
      await applier.apply(Map<String, dynamic>.from(data['changes'] as Map));
      await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
      await state.setCursor((data['nextCursor'] as num).toInt());
      hasMore = data['hasMore'] == true;
    }
  }

  @override
  Future<int> pendingCount() async {
    final count = db.outbox.id.count();
    final query = db.selectOnly(db.outbox)
      ..addColumns([count])
      ..where(db.outbox.state.equals('pending'));
    return (await query.map((r) => r.read(count)).getSingle()) ?? 0;
  }

  @override
  Future<DateTime?> lastSyncAt() => state.lastSyncAt;
}
