import 'package:drift/drift.dart' show Table, TableInfo, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/data/repositories/sync_repository_impl.dart';

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

/// Answers bootstrap and pull from lists the test prepares.
class FakeApi implements ApiConsumer {
  Map<String, dynamic> bootstrap = {};
  final List<Map<String, dynamic>> pulls = [];
  final sinceSeen = <int>[];
  Object? failWith;

  @override
  Future get(String path, {Object? data, Map<String, dynamic>? queryParameters}) async {
    if (failWith != null) throw failWith!;
    if (path.endsWith('bootstrap')) return bootstrap;
    sinceSeen.add(queryParameters!['since'] as int);
    return pulls.removeAt(0);
  }

  @override
  Future post(String path, {data, Map<String, dynamic>? queryParameters, bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future patch(String path, {data, Map<String, dynamic>? queryParameters, bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future delete(String path, {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

Map<String, dynamic> txJson(String id, {int amount = 15050, String status = 'confirmed', int v = 10}) => {
      'id': id,
      'deleted': false,
      'syncVersion': v,
      'businessDate': '2026-10-01',
      'occurredAt': null,
      'recordedAt': '2026-10-01T10:00:00.000Z',
      'contactId': null,
      'counterpartyName': 'أبو أحمد',
      'counterpartyPhone': null,
      'amount': amount,
      'currency': 'ILS',
      'channelId': null,
      'status': status,
      'note': null,
      'fields': {'col_ab12cd34': 'غرفة 3'},
      'entryKind': 'payment',
      'source': 'manual',
      'captureId': null,
      'captureRowIndex': null,
      'duplicateState': 'none',
      'duplicateOf': null,
      'version': 1,
    };

Map<String, dynamic> everything() => {
      'ledgers': [
        {'id': 'l1', 'deleted': false, 'syncVersion': 2, 'type': 'payments', 'showTime': false, 'configured': true, 'configuredAt': '2026-10-01T00:00:00.000Z'},
      ],
      'ledgerColumns': [
        {'id': 'lc1', 'deleted': false, 'syncVersion': 3, 'ledgerId': 'l1', 'key': 'amount', 'systemKey': 'amount', 'label': {'ar': 'المبلغ'}, 'required': true, 'removable': false, 'hidden': false, 'sortOrder': 1},
      ],
      'contacts': [
        {'id': 'c1', 'deleted': false, 'syncVersion': 4, 'name': 'أبو أحمد', 'phone': null, 'notes': null, 'balances': {'ILS': 30000}, 'lastEntryAt': null},
      ],
      'channels': [
        {'id': 'ch1', 'deleted': false, 'syncVersion': 5, 'key': 'jawwal_pay', 'isGlobal': true, 'label': {'ar': 'جوال باي'}, 'kind': 'wallet', 'aliases': ['jawwal'], 'enabled': true, 'sortOrder': 1},
      ],
      'channelPreferences': [
        {'id': 'ch1', 'deleted': false, 'syncVersion': 6, 'hidden': true},
      ],
      'transactions': [txJson('t1')],
      'captures': [
        {'id': 'cap1', 'deleted': false, 'syncVersion': 7, 'businessDate': '2026-10-01', 'takenAt': '2026-10-01T09:00:00.000Z', 'status': 'ready', 'pageKind': 'payments', 'errorCode': null, 'hasResult': true, 'imageDeleted': false, 'committedAt': null},
      ],
    };

void main() {
  late AppDatabase db;
  late FakeApi api;
  late FakeNetwork network;
  late SyncStateStore state;
  late SyncRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.inMemory();
    api = FakeApi();
    network = FakeNetwork();
    state = SyncStateStore(db);
    repo = SyncRepositoryImpl(
      networkInfo: network,
      remote: SyncRemoteDataSource(api),
      applier: ChangesApplier(db),
      state: state,
      db: db,
      clock: () => DateTime.utc(2026, 10, 3),
    );
    api.bootstrap = {
      'tenant': {'id': 'tn1', 'name': 'بقالة', 'currency': 'ILS'},
      'settings': {'businessName': 'بقالة'},
      'currencies': [
        {'code': 'ILS', 'exponent': 2}
      ],
      'entitlements': {'features': {}, 'limits': {}, 'usage': {}},
      'localWindowDays': 60,
      'changes': everything(),
      'cursor': 7,
    };
  });
  tearDown(() => db.close());

  Future<int> countOf(TableInfo<Table, dynamic> t) async => (await db.select(t).get()).length;

  test('the first sync takes the whole snapshot, the window and the cursor', () async {
    final result = await repo.sync();
    expect(result.isRight(), isTrue);
    expect(await state.cursor, 7);
    expect(await state.localWindowDays, 60);
    expect(await state.tenantId, 'tn1');
    expect(await repo.lastSyncAt(), DateTime.utc(2026, 10, 3).toLocal());

    final tx = await db.select(db.transactions).getSingle();
    expect(tx.amount, 15050);
    expect(tx.fields, {'col_ab12cd34': 'غرفة 3'});
    expect((await db.select(db.contacts).getSingle()).balances, {'ILS': 30000});
    expect((await db.select(db.ledgers).getSingle()).configured, isTrue);
    expect((await db.select(db.channelPreferences).getSingle()).channelId, 'ch1');
    expect((await db.select(db.captures).getSingle()).hasResult, isTrue);
  });

  test('applying the same changes twice repeats nothing', () async {
    final applier = ChangesApplier(db);
    await applier.apply(everything());
    await applier.apply(everything());
    for (final t in <TableInfo<Table, dynamic>>[db.ledgers, db.ledgerColumns, db.contacts, db.channels, db.channelPreferences, db.transactions, db.captures]) {
      expect(await countOf(t), 1);
    }
  });

  test('a change replaces the row and a tombstone removes it', () async {
    final applier = ChangesApplier(db);
    await applier.apply(everything());
    await applier.apply({
      'transactions': [txJson('t1', amount: 20000, v: 11)],
      'contacts': [
        {'id': 'c1', 'deleted': true, 'syncVersion': 12, 'name': 'x', 'balances': {}},
      ],
    });
    expect((await db.select(db.transactions).getSingle()).amount, 20000);
    expect(await countOf(db.contacts), 0);
  });

  test('a pull follows hasMore and keeps the last cursor', () async {
    await repo.sync(); // bootstrap, cursor 7
    api.pulls
      ..add({
        'changes': {'transactions': [txJson('t2', v: 8)]},
        'currencies': [{'code': 'ILS', 'exponent': 2}],
        'nextCursor': 8,
        'hasMore': true,
      })
      ..add({
        'changes': {'transactions': [txJson('t3', v: 9)]},
        'currencies': [{'code': 'ILS', 'exponent': 2}],
        'nextCursor': 9,
        'hasMore': false,
      });
    expect((await repo.sync()).isRight(), isTrue);
    expect(api.sinceSeen, [7, 8]);
    expect(await state.cursor, 9);
    expect(await countOf(db.transactions), 3);
  });

  test('a void row from the server is kept as void (the screens hide it)', () async {
    await ChangesApplier(db).apply({'transactions': [txJson('t9', status: 'void')]});
    expect((await db.select(db.transactions).getSingle()).status, 'void');
  });

  test('no connection: nothing is asked and the code says why', () async {
    network.connected = false;
    final result = await repo.sync();
    expect(result.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
    expect(await state.cursor, isNull);
  });

  test('a server error returns its code and changes nothing', () async {
    api.failWith = ServerException(const ErrorModel(code: 'DEVICE_REVOKED', status: 401));
    final result = await repo.sync();
    expect(result.fold((f) => f.code, (_) => ''), 'DEVICE_REVOKED');
    expect(await state.cursor, isNull);
  });

  test('a broken changes list is all or nothing', () async {
    final broken = everything();
    (broken['transactions'] as List).add({'id': 'bad'}); // no amount, no date: the contract is broken
    await expectLater(ChangesApplier(db).apply(broken), throwsA(anything));
    expect(await countOf(db.ledgers), 0);
    expect(await countOf(db.transactions), 0);
  });

  test('pendingCount counts the unsent facts only', () async {
    await db.into(db.outbox).insert(OutboxCompanion.insert(kind: 'transaction', payload: {'id': 'a'}, createdAtMs: 1));
    await db.into(db.outbox).insert(OutboxCompanion.insert(kind: 'transaction', payload: {'id': 'b'}, createdAtMs: 2, state: const Value('rejected')));
    expect(await repo.pendingCount(), 1);
  });
}
