import 'package:drift/drift.dart' show Table, TableInfo, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/pruner.dart';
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
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  Map<String, dynamic> bootstrap = {};
  var bootstraps = 0;

  /// The pages of `bootstrap/entries`, in order; an exception in the list is thrown instead.
  final List<Object> entryPages = [];
  final List<Map<String, dynamic>> pulls = [];
  final sinceSeen = <int>[];
  Object? failWith;

  @override
  Future get(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    if (failWith != null) throw failWith!;
    if (path.endsWith('bootstrap')) {
      bootstraps++;
      return bootstrap;
    }
    if (path.endsWith('bootstrap/entries')) {
      final page = entryPages.removeAt(0);
      if (page is Exception) throw page;
      return page;
    }
    sinceSeen.add(queryParameters!['since'] as int);
    return pulls.removeAt(0);
  }

  /// What `push` answers: given the items sent, the `results` (default: everything accepted).
  List<Map<String, dynamic>> Function(List items)? pushAnswer;
  final pushed = <List>[];

  @override
  Future post(String path,
      {data,
      Map<String, dynamic>? queryParameters,
      bool isFormData = false}) async {
    if (failWith != null) throw failWith!;
    final items = (data as Map)['items'] as List;
    pushed.add(items);
    final results = pushAnswer?.call(items) ??
        [
          for (var i = 0; i < items.length; i++)
            {'index': i, 'status': 'accepted'}
        ];
    return {'results': results, 'serverTime': '2026-10-03T10:00:00Z'};
  }

  @override
  Future patch(String path,
          {data,
          Map<String, dynamic>? queryParameters,
          bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future delete(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

Map<String, dynamic> txJson(String id,
        {int amount = 15050, String status = 'confirmed', int v = 10}) =>
    {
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
        {
          'id': 'l1',
          'deleted': false,
          'syncVersion': 2,
          'type': 'payments',
          'showTime': false,
          'configured': true,
          'configuredAt': '2026-10-01T00:00:00.000Z'
        },
      ],
      'ledgerColumns': [
        {
          'id': 'lc1',
          'deleted': false,
          'syncVersion': 3,
          'ledgerId': 'l1',
          'key': 'amount',
          'systemKey': 'amount',
          'label': {'ar': 'المبلغ'},
          'required': true,
          'removable': false,
          'hidden': false,
          'sortOrder': 1
        },
      ],
      'contacts': [
        {
          'id': 'c1',
          'deleted': false,
          'syncVersion': 4,
          'name': 'أبو أحمد',
          'phone': null,
          'notes': null,
          'balances': {'ILS': 30000},
          'lastEntryAt': null
        },
      ],
      'channels': [
        {
          'id': 'ch1',
          'deleted': false,
          'syncVersion': 5,
          'key': 'jawwal_pay',
          'isGlobal': true,
          'label': {'ar': 'جوال باي'},
          'kind': 'wallet',
          'aliases': ['jawwal'],
          'enabled': true,
          'sortOrder': 1
        },
      ],
      'channelPreferences': [
        {'id': 'ch1', 'deleted': false, 'syncVersion': 6, 'hidden': true},
      ],
      'transactions': [txJson('t1')],
      'captures': [
        {
          'id': 'cap1',
          'deleted': false,
          'syncVersion': 7,
          'businessDate': '2026-10-01',
          'takenAt': '2026-10-01T09:00:00.000Z',
          'status': 'ready',
          'pageKind': 'payments',
          'errorCode': null,
          'hasResult': true,
          'imageDeleted': false,
          'committedAt': null
        },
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
      outbox: OutboxStore(db),
      pruner: Pruner(db, state, clock: () => DateTime.utc(2026, 10, 3)),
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

  Future<int> countOf(TableInfo<Table, dynamic> t) async =>
      (await db.select(t).get()).length;

  test('a cursor that arrives as text does not stop the pull', () async {
    await state.setCursor(7);
    api.pulls.add(
        {'changes': <String, dynamic>{}, 'nextCursor': '9', 'hasMore': false});
    expect((await repo.sync()).isRight(), isTrue);
    expect(await state.cursor, 9);
  });

  test('a version that arrives as text does not stop the sync', () async {
    await ChangesApplier(db).apply({
      'contacts': [
        {
          'id': 'c9',
          'deleted': false,
          'syncVersion': '12',
          'name': 'سامر',
          'phone': null,
          'notes': null,
          'balances': {'ILS': 4000},
          'lastEntryAt': null
        },
      ],
    });
    expect((await db.select(db.contacts).getSingle()).syncVersion, 12);
  });

  test('a password the operator made is flagged, so the app asks for a new one',
      () async {
    api.failWith = ServerException(const ErrorModel(
        code: 'PERMISSION_DENIED',
        status: 403,
        extensions: {'reason': 'password_change_required'}));
    final result = await repo.sync();
    expect(result.fold((f) => f.code, (_) => ''), 'PERMISSION_DENIED');
    expect(await state.read(SyncStateStore.mustChangePasswordKey), '1');
  });

  test(
      'a big first download comes page by page and a break goes on from the page it stopped at',
      () async {
    api.bootstrap = {
      ...api.bootstrap,
      'changes': {...everything(), 'transactions': []},
      'entriesTotal': 2,
    };
    api.entryPages
      ..add({
        'transactions': [txJson('t1')],
        'total': 2,
        'nextOffset': 1,
        'hasMore': true
      })
      ..add(ServerException(const ErrorModel(code: 'TIMEOUT')));
    final seen = <SyncProgress?>[];
    final sub = repo.watchProgress().listen(seen.add);
    expect((await repo.sync()).isLeft(), isTrue);
    expect(
        await state.cursor, isNull); // not bootstrapped until every page is in
    expect(await countOf(db.transactions), 1);

    api.entryPages.add({
      'transactions': [txJson('t2')],
      'total': 2,
      'nextOffset': 2,
      'hasMore': false
    });
    expect((await repo.sync()).isRight(), isTrue);
    expect(api.bootstraps, 1); // the snapshot is not asked for again
    expect(await state.cursor, 7);
    expect(await countOf(db.transactions), 2);
    await sub.cancel();
    expect(
        seen,
        containsAllInOrder([
          (done: 1, total: 2, firstRun: true),
          (done: 2, total: 2, firstRun: true),
          null
        ]));
  });

  test('the first sync takes the whole snapshot, the window and the cursor',
      () async {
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
    expect(
        (await db.select(db.channelPreferences).getSingle()).channelId, 'ch1');
    expect((await db.select(db.captures).getSingle()).hasResult, isTrue);
  });

  test('applying the same changes twice repeats nothing', () async {
    final applier = ChangesApplier(db);
    await applier.apply(everything());
    await applier.apply(everything());
    for (final t in <TableInfo<Table, dynamic>>[
      db.ledgers,
      db.ledgerColumns,
      db.contacts,
      db.channels,
      db.channelPreferences,
      db.transactions,
      db.captures
    ]) {
      expect(await countOf(t), 1);
    }
  });

  test('a change replaces the row and a tombstone removes it', () async {
    final applier = ChangesApplier(db);
    await applier.apply(everything());
    await applier.apply({
      'transactions': [txJson('t1', amount: 20000, v: 11)],
      'contacts': [
        {
          'id': 'c1',
          'deleted': true,
          'syncVersion': 12,
          'name': 'x',
          'balances': {}
        },
      ],
    });
    expect((await db.select(db.transactions).getSingle()).amount, 20000);
    expect(await countOf(db.contacts), 0);
  });

  test('a pull follows hasMore and keeps the last cursor', () async {
    await repo.sync(); // bootstrap, cursor 7
    api.pulls
      ..add({
        'changes': {
          'transactions': [txJson('t2', v: 8)]
        },
        'currencies': [
          {'code': 'ILS', 'exponent': 2}
        ],
        'nextCursor': 8,
        'hasMore': true,
      })
      ..add({
        'changes': {
          'transactions': [txJson('t3', v: 9)]
        },
        'currencies': [
          {'code': 'ILS', 'exponent': 2}
        ],
        'nextCursor': 9,
        'hasMore': false,
      });
    expect((await repo.sync()).isRight(), isTrue);
    expect(api.sinceSeen, [7, 8]);
    expect(await state.cursor, 9);
    expect(await countOf(db.transactions), 3);
  });

  test('a void row from the server is kept as void (the screens hide it)',
      () async {
    await ChangesApplier(db).apply({
      'transactions': [txJson('t9', status: 'void')]
    });
    expect((await db.select(db.transactions).getSingle()).status, 'void');
  });

  test('no connection: nothing is asked and the code says why', () async {
    network.connected = false;
    final result = await repo.sync();
    expect(result.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
    expect(await state.cursor, isNull);
  });

  test('a server error returns its code and changes nothing', () async {
    api.failWith =
        ServerException(const ErrorModel(code: 'DEVICE_REVOKED', status: 401));
    final result = await repo.sync();
    expect(result.fold((f) => f.code, (_) => ''), 'DEVICE_REVOKED');
    expect(await state.cursor, isNull);
  });

  test('a broken changes list is all or nothing', () async {
    final broken = everything();
    (broken['transactions'] as List)
        .add({'id': 'bad'}); // no amount, no date: the contract is broken
    await expectLater(ChangesApplier(db).apply(broken), throwsA(anything));
    expect(await countOf(db.ledgers), 0);
    expect(await countOf(db.transactions), 0);
  });

  test('pendingCount counts the unsent facts only', () async {
    await db.into(db.outbox).insert(OutboxCompanion.insert(
        kind: 'transaction', payload: {'id': 'a'}, createdAtMs: 1));
    await db.into(db.outbox).insert(OutboxCompanion.insert(
        kind: 'transaction',
        payload: {'id': 'b'},
        createdAtMs: 2,
        state: const Value('rejected')));
    expect(await repo.pendingCount(), 1);
  });

  group('push', () {
    late OutboxStore outbox;
    setUp(() async {
      outbox = OutboxStore(db, nowMs: () => 1);
      await repo.sync(); // bootstrap first
      api.pushed.clear();
    });

    Future<void> queue(String id) => outbox.record(
          kind: 'contact',
          payload: {'id': id, 'name': 'x'},
          applyLocal: () async {},
        );

    test('what is queued is sent oldest first, then removed, then pulled',
        () async {
      await queue('a');
      await queue('b');
      await queue('c');
      api.pulls.add(
          {'changes': {}, 'currencies': [], 'nextCursor': 8, 'hasMore': false});
      expect((await repo.sync()).isRight(), isTrue);
      expect(api.pushed.single.map((i) => i['payload']['id']), ['a', 'b', 'c']);
      expect(await repo.pendingCount(), 0);
    });

    test('more than 100 go in several batches', () async {
      for (var i = 0; i < 230; i++) {
        await queue('x$i');
      }
      api.pulls.add(
          {'changes': {}, 'currencies': [], 'nextCursor': 8, 'hasMore': false});
      await repo.sync();
      expect(api.pushed.map((b) => b.length), [100, 100, 30]);
      expect(await repo.pendingCount(), 0);
    });

    test(
        'a rejected item stays with its reason and is not sent again; the others go',
        () async {
      await queue('a');
      await queue('b');
      api.pushAnswer = (items) => [
            {
              'index': 0,
              'status': 'rejected',
              'reason': 'phone_taken',
              'errors': [
                {'field': 'phone', 'code': 'taken', 'message': 'm'}
              ]
            },
            {'index': 1, 'status': 'duplicate'},
          ];
      api.pulls.add(
          {'changes': {}, 'currencies': [], 'nextCursor': 8, 'hasMore': false});
      await repo.sync();
      expect(await repo.pendingCount(), 0);
      final rows = await db.select(db.outbox).get();
      expect(rows, hasLength(1));
      expect(rows.single.state, 'rejected');
      expect(rows.single.rejectReason, 'phone_taken');
      expect(rows.single.rejectErrors, contains('phone'));

      api.pushed.clear();
      api.pulls.add(
          {'changes': {}, 'currencies': [], 'nextCursor': 8, 'hasMore': false});
      await repo.sync();
      expect(api.pushed, isEmpty);
    });

    test(
        'no connection keeps everything and the same batch is sent again later',
        () async {
      await queue('a');
      api.failWith = ServerException(const ErrorModel(code: 'NETWORK_ERROR'));
      final result = await repo.sync();
      // the phone has internet, so it is the server that did not answer
      expect(result.fold((f) => f.code, (_) => ''), 'SERVER_UNREACHABLE');
      expect(await repo.pendingCount(), 1);
      expect((await db.select(db.outbox).getSingle()).attempts, 1);

      api.failWith = null;
      api.pulls.add(
          {'changes': {}, 'currencies': [], 'nextCursor': 8, 'hasMore': false});
      await repo.sync();
      expect(api.pushed.single.single['payload']['id'], 'a');
      expect(await repo.pendingCount(), 0);
    });

    test(
        'a break between two batches loses nothing: the first is gone, the rest is still queued',
        () async {
      for (var i = 0; i < 150; i++) {
        await queue('x$i');
      }
      var calls = 0;
      api.pushAnswer = (items) {
        calls++;
        if (calls == 2) {
          throw ServerException(const ErrorModel(code: 'TIMEOUT'));
        }
        return [
          for (var i = 0; i < items.length; i++)
            {'index': i, 'status': 'accepted'}
        ];
      };
      final result = await repo.sync();
      expect(result.fold((f) => f.code, (_) => ''), 'SERVER_UNREACHABLE');
      expect(await repo.pendingCount(), 50);
    });

    test('a revoked phone sends nothing more and keeps its queue', () async {
      await queue('a');
      api.failWith = ServerException(
          const ErrorModel(code: 'DEVICE_REVOKED', status: 401));
      final result = await repo.sync();
      expect(result.fold((f) => f.code, (_) => ''), 'DEVICE_REVOKED');
      expect(await repo.pendingCount(), 1);
    });

    test('the change and its queue item are written together or not at all',
        () async {
      await expectLater(
        outbox.record(
          kind: 'contact',
          payload: {'id': 'z'},
          applyLocal: () async {
            await ChangesApplier(db).apply({
              'transactions': [txJson('t1')]
            });
            throw StateError('boom');
          },
        ),
        throwsStateError,
      );
      expect(await countOf(db.transactions), 1); // only the bootstrap one
      expect(await repo.pendingCount(), 0);

      await outbox.record(
        kind: 'transaction',
        payload: {'id': 't7'},
        applyLocal: () => ChangesApplier(db).apply({
          'transactions': [txJson('t7')]
        }),
      );
      expect(await countOf(db.transactions), 2);
      expect(await repo.pendingCount(), 1);
    });
  });
}
