import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/services/session_events.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/pruner.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class SyncRepositoryImpl extends SyncRepository {
  SyncRepositoryImpl({
    required this.networkInfo,
    required this.remote,
    required this.applier,
    required this.state,
    required this.outbox,
    required this.pruner,
    this.session,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NetworkInfo networkInfo;
  final SyncRemoteDataSource remote;
  final ChangesApplier applier;
  final SyncStateStore state;
  final OutboxStore outbox;
  final Pruner pruner;

  /// Told when the server demands a password change, so the router sends the person to that screen.
  final SessionEvents? session;
  final DateTime Function() _clock;

  static const _pageSize = 500;

  @override
  Future<Either<Failure, void>> sync() async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      final first = await state.cursor == null;
      if (first) await _bootstrap();
      // what the phone made goes first, so the pull that follows already brings the server's view of it
      await _push();
      if (!first) await _pull(); // a snapshot is already up to date
      await state.markSynced(_clock());
      // old, settled entries that the server has leave the phone (at most once a day); never worth failing a sync
      try {
        await pruner.pruneIfDue();
      } catch (_) {}
      return const Right(null);
    } on ServerException catch (e) {
      debugPrint(
          'sync failed (server): ${e.errorModel.code} ${e.errorModel.status} ${e.errorModel.detail}');
      if (e.errorModel.extensions['reason'] == 'password_change_required') {
        await state.write(SyncStateStore.mustChangePasswordKey, '1');
        session?.notifyExpired();
      }
      return Left(e.errorModel.toFailure());
    } catch (e, st) {
      // a reply that is not what the contract promises: keep the data as it was and report
      debugPrint('sync failed: $e\n$st');
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  Future<void> _bootstrap() async {
    final data = await remote.bootstrap();
    await applier.apply(Map<String, dynamic>.from(data['changes'] as Map));
    await state.writeJson(SyncStateStore.tenantKey, data['tenant']);
    await state.writeJson(SyncStateStore.settingsKey, data['settings']);
    await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
    await state.writeJson(SyncStateStore.cashKey, data['cash']);
    await _writeFlags(data);
    await state.writeJson(SyncStateStore.entitlementsKey, data['entitlements']);
    await state.write(SyncStateStore.localWindowDaysKey,
        '${(data['localWindowDays'] as num?)?.toInt() ?? SyncStateStore.defaultLocalWindowDays}');
    // last: a bootstrap that stopped halfway has no cursor, so it is simply done again
    await state.setCursor(_whole(data['cursor']));
  }

  /// Sends the unsent facts, oldest first, a batch at a time. An item the server accepted (or already had) leaves the
  /// queue; one it refused stays with its reason and is not sent again. A failed call leaves every item of its batch
  /// where it was, so the next sync sends the same batch again (the ids make that harmless).
  Future<void> _push() async {
    while (true) {
      final batch = await outbox.pending();
      if (batch.isEmpty) return;
      final Map<String, dynamic> answer;
      try {
        answer = await remote.push([
          for (final row in batch) {'kind': row.kind, 'payload': row.payload},
        ]);
      } catch (_) {
        await outbox.countAttempt(batch.map((r) => r.id));
        rethrow;
      }
      final results = (answer['results'] as List).cast<Map<String, dynamic>>();
      if (results.length != batch.length) {
        throw StateError(
            'push answered ${results.length} results for ${batch.length} items');
      }
      for (var i = 0; i < batch.length; i++) {
        final r = results.firstWhere((x) => x['index'] == i,
            orElse: () => results[i]);
        if (r['status'] == 'rejected') {
          await outbox.markRejected(
            batch[i].id,
            reason: r['reason'] as String? ?? 'unknown',
            errors: (r['errors'] as List?)?.cast<Map<String, dynamic>>(),
          );
        } else {
          await outbox.markSent(batch[i].id);
        }
      }
    }
  }

  /// A whole number from a number or from text (a bigint can arrive as `"12"`).
  static int _whole(Object? v) => v is num ? v.toInt() : int.parse('$v');

  Future<void> _pull() async {
    var hasMore = true;
    while (hasMore) {
      final since = (await state.cursor)!;
      final data = await remote.pull(since: since, limit: _pageSize);
      await applier.apply(Map<String, dynamic>.from(data['changes'] as Map));
      await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
      await state.writeJson(SyncStateStore.cashKey, data['cash']);
      await _writeFlags(data);
      await state.setCursor(_whole(data['nextCursor']));
      hasMore = data['hasMore'] == true;
    }
  }

  /// The operator's switches that come with every answer: is photo reading on, and how calmly to sync.
  Future<void> _writeFlags(Map<String, dynamic> data) async {
    if (data['captureEnabled'] is bool) {
      await state.write(
          SyncStateStore.captureEnabledKey, '${data['captureEnabled']}');
    }
    if (data['pacing'] is Map) {
      await state.writeJson(SyncStateStore.pacingKey, data['pacing']);
    }
    if (data['support'] is Map) {
      await state.writeJson(SyncStateStore.supportKey, data['support']);
    }
    // the plan's limits and the use, kept current with every answer (a pull carries them too)
    if (data['entitlements'] is Map) {
      await state.writeJson(
          SyncStateStore.entitlementsKey, data['entitlements']);
    }
  }

  @override
  Stream<bool> watchCaptureEnabled() => state.watchCaptureEnabled();

  @override
  Stream<SubscriptionAccess> watchAccess() => state
      .watchEntitlements()
      .map((e) => SubscriptionAccess.of(e, DateTime.now()));

  @override
  Future<int> pendingCount() => outbox.pendingCount();

  @override
  Future<List<RejectedFact>> rejectedFacts() async => [
        for (final r in await outbox.rejected())
          (
            kind: r.kind,
            payload: r.payload,
            reason: r.rejectReason ?? 'unknown'
          ),
      ];

  @override
  Future<DateTime?> lastSyncAt() => state.lastSyncAt;
}
