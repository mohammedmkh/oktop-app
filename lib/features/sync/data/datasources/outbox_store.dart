import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';

/// The subscription is read only (the server said so on the last sync): nothing new is recorded until it is renewed.
class SubscriptionInactiveException implements Exception {
  const SubscriptionInactiveException();

  /// What a repository returns for it; the screens show its text by the code.
  static Failure get failure => Failure(code: 'SUBSCRIPTION_INACTIVE');
}

/// The queue of facts made on the phone that the server has not accepted yet, oldest first.
///
/// Every feature that records something (an entry, an edit, a status, a contact, a channel preference, a page commit)
/// does it through [record]: the change to the phone's own tables and its queue item are written in ONE transaction,
/// so a crash can never leave one without the other. Ids (`id`, `eventId`) are UUIDv7 made by the caller on the phone;
/// they are what makes sending the same item twice harmless.
class OutboxStore {
  OutboxStore(this._db,
      {int Function()? nowMs, Future<bool> Function()? readOnly})
      : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
        _readOnly = readOnly ?? (() async => false);

  final AppDatabase _db;
  final int Function() _nowMs;

  /// Is the subscription read only? Read from what the last sync stored; renewing lifts it on the next pull.
  final Future<bool> Function() _readOnly;

  /// The most items one push may carry (the server's limit).
  static const batchSize = 100;

  /// Runs [applyLocal] (the writes to the phone's tables) and queues the fact, atomically.
  /// [kind] and [payload] are the protocol's push item (`mobile-sync-protocol.md`, section 4).
  /// Throws [SubscriptionInactiveException], writing nothing, while the subscription is read only. What was recorded
  /// before stays queued and is still sent: the server accepts it, so nothing is lost.
  Future<void> record({
    required String kind,
    required Map<String, dynamic> payload,
    required Future<void> Function() applyLocal,
  }) async {
    if (await _readOnly()) throw const SubscriptionInactiveException();
    return _db.transaction(() async {
      final entry = payload['transactionId'] ??
          (kind == 'transaction' ? payload['id'] : null);
      if (entry is String) await UnreflectedEntries(_db).remember(entry);
      await applyLocal();
      await _db.into(_db.outbox).insert(OutboxCompanion.insert(
            kind: kind,
            payload: payload,
            itemId: Value(_itemId(payload)),
            createdAtMs: _nowMs(),
          ));
    });
  }

  /// The oldest unsent items, at most [limit], in the order they were made.
  Future<List<OutboxRow>> pending({int limit = batchSize}) =>
      (_db.select(_db.outbox)
            ..where((t) => t.state.equals('pending'))
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(limit))
          .get();

  /// What the server refused, oldest first: kept on the phone, shown to the vendor with the reason.
  Future<List<OutboxRow>> rejected() => (_db.select(_db.outbox)
        ..where((t) => t.state.equals('rejected'))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .get();

  /// The server's figures arrived: see [UnreflectedEntries.settle].
  Future<void> settle() => UnreflectedEntries(_db).settle();

  /// The server has it (`accepted` or `duplicate`): the item is done.
  Future<void> markSent(int id) =>
      (_db.delete(_db.outbox)..where((t) => t.id.equals(id))).go();

  /// The server refused it and sending again will not help: keep it, with the reason, and do not send it again.
  Future<void> markRejected(int id,
          {required String reason, List<Map<String, dynamic>>? errors}) =>
      (_db.update(_db.outbox)..where((t) => t.id.equals(id))).write(
        OutboxCompanion(
          state: const Value('rejected'),
          rejectReason: Value(reason),
          rejectErrors: Value(errors == null ? null : jsonEncode(errors)),
        ),
      );

  /// A try that did not get an answer (no connection, a timeout): the items stay, only the count grows.
  Future<void> countAttempt(Iterable<int> ids) async {
    await _db.customUpdate(
      'UPDATE outbox SET attempts = attempts + 1 WHERE id IN (${ids.map((_) => '?').join(',')})',
      variables: [for (final id in ids) Variable.withInt(id)],
      updates: {_db.outbox},
    );
  }

  Future<int> pendingCount() async {
    final count = _db.outbox.id.count();
    final query = _db.selectOnly(_db.outbox)
      ..addColumns([count])
      ..where(_db.outbox.state.equals('pending'));
    return (await query.map((r) => r.read(count)).getSingle()) ?? 0;
  }

  /// [pendingCount], again every time the queue changes.
  Stream<int> watchPendingCount() {
    final count = _db.outbox.id.count();
    final query = _db.selectOnly(_db.outbox)
      ..addColumns([count])
      ..where(_db.outbox.state.equals('pending'));
    return query.map((r) => r.read(count) ?? 0).watchSingle();
  }

  Future<int> rejectedCount() async {
    final count = _db.outbox.id.count();
    final query = _db.selectOnly(_db.outbox)
      ..addColumns([count])
      ..where(_db.outbox.state.equals('rejected'));
    return (await query.map((r) => r.read(count)).getSingle()) ?? 0;
  }

  /// The id inside the payload that the server's answer is matched by.
  static String? _itemId(Map<String, dynamic> payload) => (payload['id'] ??
      payload['eventId'] ??
      payload['channelId'] ??
      payload['captureId']) as String?;
}
