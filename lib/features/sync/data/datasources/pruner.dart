import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

/// Frees the phone of old entries, safely. An entry is removed only when ALL of this holds:
///  - it is older than the local window (`localWindowDays`),
///  - the server has it (it came by sync: `syncVersion` above 0),
///  - it is settled (not `debt`, not `unverified`) and not a suspected duplicate waiting for an answer,
///  - nothing in the send queue mentions it (sent or not, accepted or refused),
///  - it does not belong to a page still being read or reviewed.
/// Customers, their balances, channels, pages and the ledger are never touched: balances are not computed from
/// entries, so removing old entries changes no balance.
class Pruner {
  Pruner(this._db, this._state, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final SyncStateStore _state;
  final DateTime Function() _clock;

  static const lastPruneKey = 'lastPruneAt';

  /// At most once a day.
  static const minGap = Duration(hours: 20);

  /// Runs [prune] when it has not run for a day. Returns how many entries were removed.
  Future<int> pruneIfDue() async {
    final last = int.tryParse(await _state.read(lastPruneKey) ?? '');
    final now = _clock();
    if (last != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(last)) < minGap) {
      return 0;
    }
    final removed = await prune();
    await _state.write(lastPruneKey, '${now.millisecondsSinceEpoch}');
    return removed;
  }

  Future<int> prune() async {
    final days = await _state.localWindowDays;
    final today = _clock();
    final first = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: days));
    final firstDay =
        '${first.year.toString().padLeft(4, '0')}-${first.month.toString().padLeft(2, '0')}-${first.day.toString().padLeft(2, '0')}';

    final queued = <String>{};
    for (final row in await _db.select(_db.outbox).get()) {
      if (row.itemId != null) queued.add(row.itemId!);
      final p = row.payload;
      if (p['transactionId'] is String) {
        queued.add(p['transactionId'] as String);
      }
      if (p['id'] is String) queued.add(p['id'] as String);
      for (final r in (p['rows'] as List? ?? const [])) {
        final id = (r as Map)['transactionId'];
        if (id is String) queued.add(id);
      }
    }
    final activePages = _db.selectOnly(_db.captures)
      ..addColumns([_db.captures.id])
      ..where(
          _db.captures.status.isIn(const ['queued', 'processing', 'ready']));

    return (_db.delete(_db.transactions)
          ..where((t) =>
              t.businessDate.isSmallerThanValue(firstDay) &
              t.syncVersion.isBiggerThanValue(0) &
              t.status.isIn(const ['debt', 'unverified']).not() &
              t.duplicateState.equals('suspected').not() &
              t.id.isNotIn(queued) &
              (t.captureId.isNull() | t.captureId.isNotInQuery(activePages))))
        .go();
  }
}
