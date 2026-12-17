import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'dart:convert';

import 'package:oktop_app/core/utils/dial_code.dart';
import 'package:oktop_app/core/database/local/app_database.dart';

/// The small facts about the sync, kept in the `sync_state` table: where to continue pulling from, the local
/// window, the business and the currencies the server told us about.
class SyncStateStore {
  SyncStateStore(this._db);

  final AppDatabase _db;

  static const cursorKey = 'cursor';

  /// A first download that is reading its transactions page by page: the snapshot's cursor, the next page and the total.
  /// The cursor is only set when every page is in, so a break goes on from the page it stopped at.
  static const bootstrapCursorKey = 'bootstrapCursor';
  static const bootstrapOffsetKey = 'bootstrapOffset';
  static const bootstrapTotalKey = 'bootstrapTotal';
  static const localWindowDaysKey = 'localWindowDays';
  static const tenantKey = 'tenant';
  static const currenciesKey = 'currencies';
  static const entitlementsKey = 'entitlements';

  /// Where to send a vendor who reaches a limit: `{whatsapp}` (the operator's number, may be empty).
  static const supportKey = 'support';
  static const settingsKey = 'settings';

  /// The cash balance per currency as of the last answer of the server (`cash` of the bootstrap and of every pull).
  static const cashKey = 'cash';

  /// The deleted people, newest first, and what was written off with each (`deletedParties` of every answer).
  static const deletedPartiesKey = 'deletedParties';

  /// '1' once the phone holds every transaction since the first day. It removes none of them.
  static const fullHistoryKey = 'fullHistory';

  /// The older transactions being downloaded once: the snapshot's cursor, the next page, and the day last tried.
  static const historyCursorKey = 'historyCursor';
  static const historyOffsetKey = 'historyOffset';
  static const historyTriedKey = 'historyTried';

  /// What «the days the phone keeps» is once it holds everything.
  static const allHistoryDays = LocalWindow.everything;

  /// Is photo reading on for this business? (the operator's emergency switch and the plan; `false` hides every reading screen)
  static const captureEnabledKey = 'captureEnabled';

  /// Is writing an entry as a sentence on for this business? (the operator's switch, Z239; off until it is turned on)
  static const voiceEnabledKey = 'voiceEnabled';
  static const personalKey = 'personal';

  /// How calmly to sync: `{delaySeconds, jitterSeconds}` set by the operator.
  static const pacingKey = 'pacing';
  static const lastSyncAtKey = 'lastSyncAt';

  /// The last rate typed for each foreign currency (books units per one unit), offered again next time.
  static const ratesKey = 'rates';

  /// '1' while the server wants the person to change the password the operator gave them before anything else.
  static const mustChangePasswordKey = 'mustChangePassword';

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

  Future<void> writeJson(String key, Object? value) {
    // numbers kept the local way belong to the business's country (Z229)
    if (key == tenantKey && value is Map) {
      homeDialCode = dialCodeOf(value['country']);
    }
    return write(key, jsonEncode(value));
  }

  /// On start: the business's dialling code, for numbers kept the local way (Z229).
  Future<void> loadHomeDialCode() async {
    final tenant = await readJson(tenantKey);
    if (tenant is Map) homeDialCode = dialCodeOf(tenant['country']);
  }

  /// The version to continue pulling from; `null` = never bootstrapped.
  Future<int?> get cursor async => int.tryParse(await read(cursorKey) ?? '');

  Future<void> setCursor(int value) => write(cursorKey, '$value');

  Future<int> get localWindowDays async => await hasFullHistory
      ? allHistoryDays
      : int.tryParse(await read(localWindowDaysKey) ?? '') ??
          defaultLocalWindowDays;

  Future<bool> get hasFullHistory async => await read(fullHistoryKey) == '1';

  /// On unless the server said otherwise (a phone that has not synced yet shows everything).
  Future<bool> get captureEnabled async =>
      (await read(captureEnabledKey)) == 'true';

  Future<bool> get voiceEnabled async =>
      (await read(voiceEnabledKey)) == 'true';

  /// A personal notebook (Z240): the people are one list. Off until the server says so.
  Future<bool> get personal async => (await read(personalKey)) == 'true';

  Stream<bool> watchPersonal() => _db
      .customSelect('select 1', readsFrom: {_db.syncState})
      .watch()
      .asyncMap((_) => personal);

  Stream<bool> watchVoiceEnabled() => _db
      .customSelect('select 1', readsFrom: {_db.syncState})
      .watch()
      .asyncMap((_) => voiceEnabled);

  /// Kept current: the flag changes when a sync brings a different answer.
  Stream<bool> watchCaptureEnabled() => _db
      .customSelect('select 1', readsFrom: {_db.syncState})
      .watch()
      .asyncMap((_) => captureEnabled);

  /// What the last sync said of the plan and the subscription, kept current.
  Stream<Object?> watchEntitlements() => _db
      .customSelect('select 1', readsFrom: {_db.syncState})
      .watch()
      .asyncMap((_) => readJson(entitlementsKey));

  /// The wait after a save: the operator's delay plus a random extra up to the jitter (seconds).
  Future<({int delay, int jitter})> get pacing async {
    final p = await readJson(pacingKey);
    return (
      delay: p is Map ? (p['delaySeconds'] as num?)?.toInt() ?? 30 : 30,
      jitter: p is Map ? (p['jitterSeconds'] as num?)?.toInt() ?? 15 : 15,
    );
  }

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
