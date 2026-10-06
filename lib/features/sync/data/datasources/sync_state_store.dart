import 'dart:convert';

import 'package:oktop_app/core/database/local/app_database.dart';

/// The small facts about the sync, kept in the `sync_state` table: where to continue pulling from, the local
/// window, the business and the currencies the server told us about.
class SyncStateStore {
  SyncStateStore(this._db);

  final AppDatabase _db;

  static const cursorKey = 'cursor';
  static const localWindowDaysKey = 'localWindowDays';
  static const tenantKey = 'tenant';
  static const currenciesKey = 'currencies';
  static const entitlementsKey = 'entitlements';
  static const settingsKey = 'settings';

  /// The cash balance per currency as of the last answer of the server (`cash` of the bootstrap and of every pull).
  static const cashKey = 'cash';
  static const lastSyncAtKey = 'lastSyncAt';

  /// How many days of ordinary transactions the phone keeps when the server did not say (platform default).
  static const defaultLocalWindowDays = 90;

  Future<String?> read(String key) async {
    final row = await (_db.select(_db.syncState)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> write(String key, String value) =>
      _db.into(_db.syncState).insertOnConflictUpdate(
            SyncStateCompanion.insert(key: key, value: value),
          );

  Future<Object?> readJson(String key) async {
    final text = await read(key);
    return text == null ? null : jsonDecode(text);
  }

  Future<void> writeJson(String key, Object? value) =>
      write(key, jsonEncode(value));

  /// The version to continue pulling from; `null` = never bootstrapped.
  Future<int?> get cursor async => int.tryParse(await read(cursorKey) ?? '');

  Future<void> setCursor(int value) => write(cursorKey, '$value');

  Future<int> get localWindowDays async =>
      int.tryParse(await read(localWindowDaysKey) ?? '') ??
      defaultLocalWindowDays;

  /// The id of the business this phone's data belongs to.
  Future<String?> get tenantId async {
    final tenant = await readJson(tenantKey);
    return tenant is Map ? tenant['id']?.toString() : null;
  }

  Future<DateTime?> get lastSyncAt async {
    final ms = int.tryParse(await read(lastSyncAtKey) ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> markSynced(DateTime at) =>
      write(lastSyncAtKey, '${at.millisecondsSinceEpoch}');

  /// Everything the phone holds about a business, for when a different business signs in or the user signs out.
  Future<void> wipeAll() async {
    await _db.transaction(() async {
      for (final table in _db.allTables) {
        await _db.delete(table).go();
      }
    });
  }
}
