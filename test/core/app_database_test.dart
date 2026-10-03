import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  TransactionsCompanion tx(String id,
          {int amount = 15050, String date = '2026-10-01'}) =>
      TransactionsCompanion.insert(
        id: id,
        businessDate: date,
        recordedAt: '2026-10-01T10:00:00Z',
        amount: amount,
        currency: 'ILS',
        status: 'confirmed',
      );

  test(
      'a transaction keeps its money as an integer and its extra fields as a map',
      () async {
    await db.into(db.transactions).insert(
          tx('t1').copyWith(fields: const Value({'col_ab12cd34': 'غرفة 3'})),
        );
    final row = await db.select(db.transactions).getSingle();
    expect(row.amount, 15050);
    expect(row.fields, {'col_ab12cd34': 'غرفة 3'});
    expect(row.entryKind, 'payment');
    expect(row.duplicateState, 'none');
  });

  test('a contact keeps its balances by currency', () async {
    await db.into(db.contacts).insert(ContactsCompanion.insert(
          id: 'c1',
          name: 'أبو أحمد',
          balances: const Value({'ILS': 120000}),
        ));
    final row = await db.select(db.contacts).getSingle();
    expect(row.balances, {'ILS': 120000});
  });

  test('a channel keeps its label and aliases', () async {
    await db.into(db.channels).insert(ChannelsCompanion.insert(
          id: 'ch1',
          isGlobal: true,
          label: const {'ar': 'جوال باي'},
          kind: 'wallet',
          aliases: const Value(['jawwal', 'جوال']),
          enabled: true,
          sortOrder: 1,
        ));
    final row = await db.select(db.channels).getSingle();
    expect(row.label['ar'], 'جوال باي');
    expect(row.aliases, ['jawwal', 'جوال']);
  });

  test('saving the same id twice replaces the row (a pull can repeat)',
      () async {
    await db
        .into(db.transactions)
        .insertOnConflictUpdate(tx('t1', amount: 100));
    await db
        .into(db.transactions)
        .insertOnConflictUpdate(tx('t1', amount: 200));
    final rows = await db.select(db.transactions).get();
    expect(rows, hasLength(1));
    expect(rows.single.amount, 200);
  });

  test('the outbox comes back oldest first', () async {
    for (final kind in ['transaction', 'contact', 'transaction.edit']) {
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            kind: kind,
            payload: {'id': kind},
            createdAtMs: 1,
          ));
    }
    final rows = await (db.select(db.outbox)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    expect(rows.map((r) => r.kind),
        ['transaction', 'contact', 'transaction.edit']);
    expect(rows.first.state, 'pending');
    expect(rows.first.attempts, 0);
  });

  test('a failed batch leaves nothing behind', () async {
    await expectLater(
      db.transaction(() async {
        await db.into(db.transactions).insert(tx('t1'));
        throw StateError('boom');
      }),
      throwsStateError,
    );
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  test('sync state is a key/value store', () async {
    await db.into(db.syncState).insertOnConflictUpdate(
        SyncStateCompanion.insert(key: 'cursor', value: '5'));
    await db.into(db.syncState).insertOnConflictUpdate(
        SyncStateCompanion.insert(key: 'cursor', value: '9'));
    final rows = await db.select(db.syncState).get();
    expect(rows.single.value, '9');
  });
}
