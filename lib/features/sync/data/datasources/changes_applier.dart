import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';

/// Writes the `changes` of a bootstrap or a pull into the local database. Every entity is an upsert by `id`, so
/// applying the same changes twice leaves the same data; `deleted: true` (a tombstone) removes the row.
class ChangesApplier {
  ChangesApplier(this._db);

  final AppDatabase _db;

  /// [changes] is the server's object: entity name → list of entities. Unknown entities are ignored (a newer server).
  /// All or nothing: a failure in the middle leaves the previous data as it was.
  Future<void> apply(Map<String, dynamic> changes) => _db.transaction(() async {
        // the customers whose figures arrive now: what the phone added to them is in those figures from this write on
        final arrived = <String>{};
        for (final m in _list(changes['ledgers'])) {
          if (_deleted(m)) {
            await (_db.delete(_db.ledgers)..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          await _db.into(_db.ledgers).insertOnConflictUpdate(
                LedgersCompanion.insert(
                  id: _id(m),
                  type: Value(m['type'] as String?),
                  showTime: Value(m['showTime'] == true),
                  configured: Value(m['configured'] == true),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['ledgerColumns'])) {
          if (_deleted(m)) {
            await (_db.delete(_db.ledgerColumns)
                  ..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          await _db.into(_db.ledgerColumns).insertOnConflictUpdate(
                LedgerColumnsCompanion.insert(
                  id: _id(m),
                  ledgerId: m['ledgerId'] as String,
                  key: m['key'] as String,
                  systemKey: Value(m['systemKey'] as String?),
                  label: _map(m['label']),
                  required: m['required'] == true,
                  removable: m['removable'] == true,
                  hidden: m['hidden'] == true,
                  sortOrder: _int(m['sortOrder']),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['contacts'])) {
          if (_deleted(m)) {
            // deleted elsewhere: his name is written on his entries before he goes, so the records still show it
            final gone = await (_db.select(_db.contacts)
                  ..where((t) => t.id.equals(_id(m))))
                .getSingleOrNull();
            if (gone != null) {
              await (_db.update(_db.transactions)
                    ..where((t) =>
                        t.contactId.equals(gone.id) &
                        t.counterpartyName.isNull()))
                  .write(TransactionsCompanion(
                      counterpartyName: Value(gone.name)));
            }
            await (_db.delete(_db.contacts)..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          arrived.add(_id(m));
          await _db.into(_db.contacts).insertOnConflictUpdate(
                ContactsCompanion.insert(
                  id: _id(m),
                  name: m['name'] as String,
                  kind: Value(m['kind'] as String? ?? 'customer'),
                  phone: Value(m['phone'] as String?),
                  notes: Value(m['notes'] as String?),
                  balances: Value({
                    for (final e in _map(m['balances']).entries)
                      e.key: (e.value as num).toInt(),
                  }),
                  lastEntryAt: Value(m['lastEntryAt'] as String?),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['channels'])) {
          if (_deleted(m)) {
            await (_db.delete(_db.channels)..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          await _db.into(_db.channels).insertOnConflictUpdate(
                ChannelsCompanion.insert(
                  id: _id(m),
                  key: Value(m['key'] as String?),
                  isGlobal: m['isGlobal'] == true,
                  label: _map(m['label']),
                  kind: m['kind'] as String,
                  aliases: Value([
                    for (final a in (m['aliases'] as List? ?? const []))
                      a.toString(),
                  ]),
                  enabled: m['enabled'] != false,
                  sortOrder: _int(m['sortOrder']),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['channelPreferences'])) {
          // the envelope id of a preference is its channel id
          if (_deleted(m)) {
            await (_db.delete(_db.channelPreferences)
                  ..where((t) => t.channelId.equals(_id(m))))
                .go();
            continue;
          }
          await _db.into(_db.channelPreferences).insertOnConflictUpdate(
                ChannelPreferencesCompanion.insert(
                  channelId: _id(m),
                  hidden: m['hidden'] == true,
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['transactions'])) {
          if (_deleted(m)) {
            await (_db.delete(_db.transactions)
                  ..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          await _db.into(_db.transactions).insertOnConflictUpdate(
                TransactionsCompanion.insert(
                  id: _id(m),
                  businessDate: m['businessDate'] as String,
                  occurredAt: Value(m['occurredAt'] as String?),
                  recordedAt: m['recordedAt'] as String,
                  contactId: Value(m['contactId'] as String?),
                  // no name from the server never erases the one the phone has
                  counterpartyName: m['counterpartyName'] == null
                      ? const Value.absent()
                      : Value(m['counterpartyName'] as String),
                  counterpartyPhone: Value(m['counterpartyPhone'] as String?),
                  amount: _int(m['amount']),
                  currency: m['currency'] as String,
                  channelId: Value(m['channelId'] as String?),
                  status: m['status'] as String,
                  note: Value(m['note'] as String?),
                  fields: Value(_map(m['fields'])),
                  entryKind: Value(m['entryKind'] as String? ?? 'payment'),
                  source: Value(m['source'] as String? ?? 'manual'),
                  captureId: Value(m['captureId'] as String?),
                  captureRowIndex:
                      Value((m['captureRowIndex'] as num?)?.toInt()),
                  duplicateState:
                      Value(m['duplicateState'] as String? ?? 'none'),
                  duplicateOf: Value(m['duplicateOf'] as String?),
                  version: Value(_int(m['version'], 1)),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        for (final m in _list(changes['captures'])) {
          if (_deleted(m)) {
            await (_db.delete(_db.captures)..where((t) => t.id.equals(_id(m))))
                .go();
            continue;
          }
          // `resultJson` (the reviewed result, fetched separately) is not in the pull: a stored one is left alone
          await _db.into(_db.captures).insertOnConflictUpdate(
                CapturesCompanion.insert(
                  id: _id(m),
                  businessDate: m['businessDate'] as String,
                  takenAt: m['takenAt'] as String,
                  status: m['status'] as String,
                  pageKind: Value(m['pageKind'] as String?),
                  errorCode: Value(m['errorCode'] as String?),
                  hasResult: Value(m['hasResult'] == true),
                  imageDeleted: Value(m['imageDeleted'] == true),
                  committedAt: Value(m['committedAt'] as String?),
                  syncVersion: Value(_int(m['syncVersion'])),
                ),
              );
        }
        // in the same write as the figures, so the total never counts a sent entry twice for a moment
        await UnreflectedEntries(_db).settleFor(arrived);
      });

  static Iterable<Map<String, dynamic>> _list(Object? v) =>
      (v as List? ?? const []).cast<Map<String, dynamic>>();

  static bool _deleted(Map<String, dynamic> m) => m['deleted'] == true;

  static String _id(Map<String, dynamic> m) => m['id'] as String;

  /// A whole number from a number or from text (a bigint can arrive as `"12"`).
  static int _int(Object? v, [int fallback = 0]) => v is num
      ? v.toInt()
      : (v is String ? int.tryParse(v) ?? fallback : fallback);

  static Map<String, dynamic> _map(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
}
