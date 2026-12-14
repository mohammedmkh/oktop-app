import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/logic/gather_notices.dart';
import 'package:oktop_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

/// The notices are kept on the phone (`sync_state`), like the reminders; signing out wipes them.
class NotificationsRepositoryImpl extends NotificationsRepository {
  NotificationsRepositoryImpl({
    required this.db,
    required this.state,
    required this.reminders,
    required this.sync,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final SyncStateStore state;
  final RemindersRepository reminders;
  final SyncRepository sync;
  final DateTime Function() _clock;

  static const key = 'notices';

  /// One read-and-write at a time: two screens may be listening.
  Future<void> _queue = Future.value();

  Future<T> _alone<T>(Future<T> Function() work) {
    final done = _queue.then((_) => work());
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<List<AppNotice>> _read() async {
    final raw = await state.readJson(key);
    return raw is List
        ? [
            for (final n in raw)
              AppNotice.fromJson((n as Map).cast<String, dynamic>())
          ]
        : <AppNotice>[];
  }

  Future<void> _write(List<AppNotice> notices) =>
      state.writeJson(key, [for (final n in notices) n.toJson()]);

  Future<List<AppNotice>> _gather() => _alone(() async {
        final stored = await _read();
        final all = gatherNotices(
          stored: stored,
          reminders: await reminders.watch().first,
          minuteOfDay: await reminders.minuteOfDay(),
          access: await sync.watchAccess().first,
          rejected: await sync.rejectedFacts(),
          now: _clock(),
        );
        // written only when something is new, or writing would wake the watch for ever
        if (all.any((n) => !stored.any((s) => s.id == n.id))) await _write(all);
        return all..sort((a, b) => b.at.compareTo(a.at));
      });

  @override
  Stream<List<AppNotice>> watch() => db
      .customSelect('select 1',
          readsFrom: {db.syncState, db.contacts, db.outbox})
      .watch()
      .asyncMap((_) async => [
            for (final n in await _gather())
              if (!n.cleared) n
          ]);

  @override
  Future<void> markRead([String? id]) => _alone(() async => _write([
        for (final n in await _read()) id == null || n.id == id ? n.asRead() : n
      ]));

  @override
  Future<void> clear() => _alone(
      () async => _write([for (final n in await _read()) n.asCleared()]));
}
