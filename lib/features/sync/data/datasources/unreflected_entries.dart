import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';

/// What an entry counts as in the money figures.
class EntrySnapshot {
  const EntrySnapshot({
    required this.contactId,
    required this.kind,
    required this.currency,
    required this.amount,
    required this.status,
  });

  final String? contactId;
  final String kind;
  final String currency;
  final int amount;
  final String status;

  static EntrySnapshot? ofJson(Object? v) => v is Map
      ? EntrySnapshot(
          contactId: v['contactId'] as String?,
          kind: v['entryKind'] as String? ?? 'payment',
          currency: v['currency'] as String? ?? '',
          amount: (v['amount'] as num?)?.toInt() ?? 0,
          status: v['status'] as String? ?? 'confirmed',
        )
      : null;

  Map<String, dynamic> toJson() => {
        'contactId': contactId,
        'entryKind': kind,
        'currency': currency,
        'amount': amount,
        'status': status,
      };
}

/// An entry the server's balances do not show yet: what they still count ([before]) and what the phone has now
/// ([now]). `null` = counts for nothing.
typedef EntryChange = ({EntrySnapshot? before, EntrySnapshot? now});

/// The difference between the server's balances and the phone's entries: every entry added, edited, cancelled or
/// brought back since the last figures arrived. Kept until a pull brings figures that include it, so a balance never
/// moves back and forth between the send and the answer.
class UnreflectedEntries {
  UnreflectedEntries(this._db);

  final AppDatabase _db;

  static const key = 'unreflected';

  /// Called just before an entry changes: keeps what it was the first time it is touched.
  Future<void> remember(String id) async {
    final map = await _map();
    if (map.containsKey(id)) return;
    final row = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    map[id] = row == null ? null : _of(row)?.toJson();
    await _write(map);
  }

  Future<List<EntryChange>> changes() async {
    final map = await _map();
    final waiting = await _rows('pending');
    final sent = <String, Map<String, dynamic>>{
      for (final r in waiting)
        if (r.kind == 'transaction')
          r.payload['id'] as String? ?? 'row:${r.id}': r.payload,
    };
    // a cancel queued before the app kept what entries were: its first change says whether the server counted it
    final cancels = <String, bool>{};
    for (final r in waiting.where((r) => r.kind == 'transaction.status')) {
      final id = r.payload['transactionId'] as String;
      if (!map.containsKey(id) && !sent.containsKey(id)) {
        cancels.putIfAbsent(id, () => r.payload['status'] == 'void');
      }
    }
    final refused = await refusedIds();
    final ids = {...map.keys, ...sent.keys, ...cancels.keys}
      ..removeAll(refused);
    final local = {
      for (final t in await (_db.select(_db.transactions)
            ..where((t) => t.id.isIn(ids)))
          .get())
        t.id: t,
    };
    return [
      for (final id in ids)
        (
          before: cancels[id] == true && local[id] != null
              ? _counted(local[id]!)
              : EntrySnapshot.ofJson(map[id]),
          now: local[id] != null
              ? _of(local[id]!)
              : EntrySnapshot.ofJson(sent[id]),
        ),
    ];
  }

  /// The new entries the server refused: they stay on the phone to be seen, and count nowhere.
  Future<Set<String>> refusedIds() async => {
        for (final r in await _rows('rejected'))
          if (r.kind == 'transaction' && r.payload['id'] is String)
            r.payload['id'] as String,
      };

  /// After the server's figures arrived: what has nothing left to send is in them now.
  Future<void> settle() async {
    final map = await _map();
    if (map.isEmpty) return;
    final waiting = <String>{
      for (final r in await _rows('pending'))
        if ((r.payload['transactionId'] ??
                (r.kind == 'transaction' ? r.payload['id'] : null))
            case final String id)
          id,
    };
    map.removeWhere((id, _) => !waiting.contains(id));
    await _write(map);
  }

  /// The figures of [contactIds] arrived: what has nothing left to send for those customers is in them now. Called in the
  /// write that stores the figures, so there is no moment in which the figures and the entry are both counted.
  Future<void> settleFor(Set<String> contactIds) async {
    if (contactIds.isEmpty) return;
    final map = await _map();
    if (map.isEmpty) return;
    final waiting = <String>{
      for (final r in await _rows('pending'))
        if ((r.payload['transactionId'] ??
                (r.kind == 'transaction' ? r.payload['id'] : null))
            case final String id)
          id,
    };
    final rows = {
      for (final t in await (_db.select(_db.transactions)
            ..where((t) => t.id.isIn(map.keys)))
          .get())
        t.id: t.contactId,
    };
    map.removeWhere((id, before) {
      if (waiting.contains(id)) return false;
      final contact =
          rows[id] ?? (before is Map ? before['contactId'] as String? : null);
      return contact != null && contactIds.contains(contact);
    });
    await _write(map);
  }

  /// A cancelled entry counts for nothing.
  static EntrySnapshot? _of(TransactionRow t) =>
      t.status == 'void' ? null : _counted(t);

  static EntrySnapshot _counted(TransactionRow t) => EntrySnapshot(
        contactId: t.contactId,
        kind: t.entryKind,
        currency: t.currency,
        amount: t.amount,
        status: t.status == 'void' ? 'confirmed' : t.status,
      );

  Future<List<OutboxRow>> _rows(String state) => (_db.select(_db.outbox)
        ..where((t) => t.state.equals(state))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .get();

  Future<Map<String, dynamic>> _map() async {
    final row = await (_db.select(_db.syncState)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(jsonDecode(row!.value) as Map);
  }

  Future<void> _write(Map<String, dynamic> map) =>
      _db.into(_db.syncState).insertOnConflictUpdate(
            SyncStateCompanion.insert(key: key, value: jsonEncode(map)),
          );
}
