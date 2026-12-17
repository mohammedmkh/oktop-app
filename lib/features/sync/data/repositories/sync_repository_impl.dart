import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/services/session_events.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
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
    this.session,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NetworkInfo networkInfo;
  final SyncRemoteDataSource remote;
  final ChangesApplier applier;
  final SyncStateStore state;
  final OutboxStore outbox;

  /// Told when the server demands a password change, so the router sends the person to that screen.
  final SessionEvents? session;
  final DateTime Function() _clock;

  static const _pageSize = 500;
  static const _entriesPage = 1000;

  final _progress = StreamController<SyncProgress?>.broadcast();

  @override
  Stream<SyncProgress?> watchProgress() => _progress.stream;

  @override
  Future<Either<Failure, void>> sync() async {
    final first = await state.cursor == null;
    // a phone with nothing on it shows the download screen at once, even before it knows it is offline
    if (first) _progress.add((done: 0, total: null, firstRun: true));
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      if (first) await _bootstrap();
      // what the phone made goes first, so the pull that follows already brings the server's view of it
      await _push();
      if (!first) await _pull(); // a snapshot is already up to date
      // the figures that just arrived include everything that was sent
      await outbox.settle();
      await state.markSynced(_clock());
      _progress.add(null);
      // a phone set up before it kept everything gets the older entries once, quietly; never worth failing a sync
      try {
        if (!first) await _downloadHistory();
      } catch (e) {
        debugPrint('older entries not downloaded: $e');
      }
      return const Right(null);
    } on ServerException catch (e) {
      debugPrint(
          'sync failed (server): ${e.errorModel.code} ${e.errorModel.status} ${e.errorModel.detail}');
      if (e.errorModel.extensions['reason'] == 'password_change_required') {
        await state.write(SyncStateStore.mustChangePasswordKey, '1');
        session?.notifyExpired();
      }
      final failure = e.errorModel.toFailure();
      // the phone has internet but the server did not answer in time: say so, not «no connection»
      if (failure.isNetwork && await networkInfo.isConnected) {
        return Left(Failure(code: 'SERVER_UNREACHABLE'));
      }
      return Left(failure);
    } catch (e, st) {
      // a reply that is not what the contract promises: keep the data as it was and report
      debugPrint('sync failed: $e\n$st');
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  /// The first download: everything but the transactions, then the transactions a page at a time with a real count.
  /// A break goes on from the page it stopped at; an older server that sends them all at once still works.
  Future<void> _bootstrap() async {
    final started =
        int.tryParse(await state.read(SyncStateStore.bootstrapCursorKey) ?? '');
    if (started != null) return _bootstrapEntries(started);
    final data = await remote.bootstrap(entriesLater: true);
    await applier.apply(Map<String, dynamic>.from(data['changes'] as Map));
    if (data['history'] == 'all') {
      await state.write(SyncStateStore.historyCursorKey, 'bootstrap');
    }
    await state.writeJson(SyncStateStore.tenantKey, data['tenant']);
    await state.writeJson(SyncStateStore.settingsKey, data['settings']);
    await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
    await state.writeJson(SyncStateStore.cashKey, data['cash']);
    await _keepDeleted(data);
    await _writeFlags(data);
    await state.writeJson(SyncStateStore.entitlementsKey, data['entitlements']);
    await state.write(SyncStateStore.localWindowDaysKey,
        '${(data['localWindowDays'] as num?)?.toInt() ?? SyncStateStore.defaultLocalWindowDays}');
    final total = data['entriesTotal'];
    if (total is num) {
      await state.write(SyncStateStore.bootstrapTotalKey, '${total.toInt()}');
      await state.write(SyncStateStore.bootstrapOffsetKey, '0');
      await state.write(
          SyncStateStore.bootstrapCursorKey, '${_whole(data['cursor'])}');
      return _bootstrapEntries(_whole(data['cursor']));
    }
    // last: a bootstrap that stopped halfway has no cursor, so it is simply done again
    await state.setCursor(_whole(data['cursor']));
    await _markFullHistory();
  }

  Future<void> _markFullHistory() async {
    if (await state.read(SyncStateStore.historyCursorKey) != null) {
      await state.write(SyncStateStore.fullHistoryKey, '1');
    }
  }

  /// The transactions older than what the phone already holds, page by page, going on after a break. An older server
  /// does not know how to send them: asked again another day.
  Future<void> _downloadHistory() async {
    if (await state.hasFullHistory) return;
    var cursor =
        int.tryParse(await state.read(SyncStateStore.historyCursorKey) ?? '');
    var offset =
        int.tryParse(await state.read(SyncStateStore.historyOffsetKey) ?? '') ??
            0;
    if (cursor == null) {
      final today = _clock().toIso8601String().substring(0, 10);
      if (await state.read(SyncStateStore.historyTriedKey) == today) return;
      await state.write(SyncStateStore.historyTriedKey, today);
      final data = await remote.bootstrap(entriesLater: true);
      if (data['history'] != 'all') return;
      cursor = _whole(data['cursor']);
      offset = 0;
      await state.write(SyncStateStore.historyCursorKey, '$cursor');
      await state.write(SyncStateStore.historyOffsetKey, '0');
    }
    var more = true;
    while (more) {
      final page = await remote.bootstrapEntries(
          cursor: cursor, offset: offset, limit: _entriesPage);
      // what was changed here meanwhile and not sent yet is not overwritten
      final waiting = {
        for (final r in await outbox.pending(limit: 100000))
          r.payload['transactionId'] ?? r.payload['id']
      };
      await applier.apply({
        'transactions': [
          for (final t in page['transactions'] as List)
            if (!waiting.contains((t as Map)['id'])) t
        ]
      });
      offset = _whole(page['nextOffset']);
      more = page['hasMore'] == true;
      await state.write(SyncStateStore.historyOffsetKey, '$offset');
    }
    await state.write(SyncStateStore.fullHistoryKey, '1');
  }

  Future<void> _bootstrapEntries(int cursor) async {
    var offset = int.tryParse(
            await state.read(SyncStateStore.bootstrapOffsetKey) ?? '') ??
        0;
    var total =
        int.tryParse(await state.read(SyncStateStore.bootstrapTotalKey) ?? '');
    var more = true;
    while (more) {
      _progress.add((done: offset, total: total, firstRun: true));
      final page = await remote.bootstrapEntries(
          cursor: cursor, offset: offset, limit: _entriesPage);
      await applier.apply({'transactions': page['transactions']});
      offset = _whole(page['nextOffset']);
      total = _whole(page['total']);
      more = page['hasMore'] == true;
      await state.write(SyncStateStore.bootstrapOffsetKey, '$offset');
    }
    _progress.add((done: offset, total: total, firstRun: true));
    // every page is in: the phone is bootstrapped, and goes on with pulls from the snapshot's cursor
    await state.setCursor(cursor);
    await state.write(SyncStateStore.bootstrapCursorKey, '');
    await _markFullHistory();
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
    var received = 0;
    while (hasMore) {
      final since = (await state.cursor)!;
      final data = await remote.pull(since: since, limit: _pageSize);
      final changes = Map<String, dynamic>.from(data['changes'] as Map);
      await applier.apply(changes);
      received +=
          changes.values.whereType<List>().fold(0, (n, l) => n + l.length);
      // more than one page: a big catch-up, shown with what has come so far (the server does not say how much is left)
      if (data['hasMore'] == true) {
        _progress.add((done: received, total: null, firstRun: false));
      }
      await state.writeJson(SyncStateStore.currenciesKey, data['currencies']);
      await state.writeJson(SyncStateStore.cashKey, data['cash']);
      await _keepDeleted(data);
      await _writeFlags(data);
      await state.setCursor(_whole(data['nextCursor']));
      hasMore = data['hasMore'] == true;
    }
  }

  /// The deleted people with what was written off with each; an older server sends none.
  Future<void> _keepDeleted(Map<String, dynamic> data) async {
    if (data['deletedParties'] is List) {
      await state.writeJson(
          SyncStateStore.deletedPartiesKey, data['deletedParties']);
    }
  }

  /// The operator's switches that come with every answer: is photo reading on, and how calmly to sync.
  Future<void> _writeFlags(Map<String, dynamic> data) async {
    if (data['captureEnabled'] is bool) {
      await state.write(
          SyncStateStore.captureEnabledKey, '${data['captureEnabled']}');
    }
    if (data['voiceEnabled'] is bool) {
      await state.write(
          SyncStateStore.voiceEnabledKey, '${data['voiceEnabled']}');
    }
    if (data['personal'] is bool) {
      await state.write(SyncStateStore.personalKey, '${data['personal']}');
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
  Stream<bool> watchVoiceEnabled() => state.watchVoiceEnabled();

  @override
  Stream<bool> watchPersonal() => state.watchPersonal();

  @override
  Stream<SubscriptionAccess> watchAccess() => state
      .watchEntitlements()
      .map((e) => SubscriptionAccess.of(e, DateTime.now()));

  @override
  Future<int> pendingCount() => outbox.pendingCount();

  @override
  Stream<int> watchPending() => outbox.watchPendingCount();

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
