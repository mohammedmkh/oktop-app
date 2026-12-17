import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';

void main() {
  test(
      'what the server does not show yet: an edit counts at once, a sent entry stays until its figures arrive, a refused one counts nowhere',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final outbox = OutboxStore(db);
    final unreflected = UnreflectedEntries(db);
    Future<void> put(String id, int amount) =>
        db.into(db.transactions).insertOnConflictUpdate(
              TransactionsCompanion.insert(
                id: id,
                businessDate: '2026-12-14',
                recordedAt: '2026-12-14T10:00:00Z',
                amount: amount,
                currency: 'ILS',
                status: 'confirmed',
              ),
            );
    Future<List<(int?, int?)>> changes() async => [
          for (final c in await unreflected.changes())
            (c.before?.amount, c.now?.amount)
        ];

    await put('a', 100); // as the server has it
    await outbox.record(
        kind: 'transaction.edit',
        payload: {'transactionId': 'a', 'eventId': 'e1'},
        applyLocal: () => put('a', 999));
    expect(await changes(), [(100, 999)]);

    await outbox.markSent((await outbox.pending()).single.id);
    expect(await changes(), [(100, 999)], reason: 'sent, figures not here yet');
    await outbox.settle();
    expect(await changes(), isEmpty);

    await outbox.record(
        kind: 'transaction',
        payload: {'id': 'b'},
        applyLocal: () => put('b', 50));
    await outbox.markRejected((await outbox.pending()).single.id, reason: 'x');
    expect(await changes(), isEmpty);
    expect(await unreflected.refusedIds(), {'b'});
  });

  test(
      'the figures of a customer settle his sent entry in the same write: no moment counts it twice',
      () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final outbox = OutboxStore(db);
    await outbox.record(
        kind: 'transaction',
        payload: {'id': 'n'},
        applyLocal: () => db.into(db.transactions).insert(
              TransactionsCompanion.insert(
                id: 'n',
                businessDate: '2026-12-17',
                recordedAt: '2026-12-17T10:00:00Z',
                amount: 500,
                currency: 'ILS',
                status: 'confirmed',
                contactId: const Value('c1'),
                entryKind: const Value('debt'),
              ),
            ));
    await outbox.markSent((await outbox.pending()).single.id);
    expect(await UnreflectedEntries(db).changes(), hasLength(1));

    await ChangesApplier(db).apply({
      'contacts': [
        {
          'id': 'c1',
          'name': 'x',
          'balances': {'ILS': 500},
          'syncVersion': 2
        }
      ]
    });
    expect(await UnreflectedEntries(db).changes(), isEmpty);
  });
}
