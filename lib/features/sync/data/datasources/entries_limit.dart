import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

/// The plan's cap on entries (`entries_total`), checked on the phone before something is recorded, so a vendor at the limit
/// is told at once instead of finding the entry refused on the next sync. The server still decides: this only mirrors it.
class EntriesLimit {
  EntriesLimit(this._db, this._state);

  final AppDatabase _db;
  final SyncStateStore _state;

  /// The failure to return when [adding] more entries would pass the limit; `null` when there is room (or no limit).
  /// Carries `limit` and `whatsapp` (the operator's number, may be empty) in its extensions.
  Future<Failure?> reached({int adding = 1}) async {
    final entitlements = await _state.readJson(SyncStateStore.entitlementsKey);
    if (entitlements is! Map) return null;
    final limits = entitlements['limits'];
    final usage = entitlements['usage'];
    final limit =
        limits is Map ? (limits['entries_total'] as num?)?.toInt() : null;
    if (limit == null) return null; // unlimited
    final used =
        usage is Map ? (usage['entries_total'] as num?)?.toInt() ?? 0 : 0;
    // what the phone recorded and has not sent yet is not in the server's count
    final pending = await (_db.select(_db.outbox)
          ..where(
              (t) => t.kind.equals('transaction') & t.state.equals('pending')))
        .get();
    final waiting =
        pending.where((r) => (r.payload['status'] ?? '') != 'void').length;
    if (used + waiting + adding <= limit) return null;
    final support = await _state.readJson(SyncStateStore.supportKey);
    return Failure(code: 'ENTRIES_LIMIT', extensions: {
      'limit': limit,
      'whatsapp': support is Map ? support['whatsapp']?.toString() ?? '' : '',
    });
  }
}
