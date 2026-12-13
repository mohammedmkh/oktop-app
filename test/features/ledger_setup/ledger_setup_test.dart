import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/currencies/domain/usecases/currencies_usecases.dart';
import 'package:oktop_app/features/ledger_setup/data/datasources/ledger_setup_remote_data_source.dart';
import 'package:oktop_app/features/ledger_setup/data/repositories/ledger_setup_repository_impl.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/usecases/ledger_setup_usecases.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class FakeApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  Object? error;
  Map<String, dynamic>? body;
  @override
  Future post(String path,
      {data,
      Map<String, dynamic>? queryParameters,
      bool isFormData = false}) async {
    body = Map<String, dynamic>.from(data as Map);
    if (error != null) throw error!;
    return {};
  }

  @override
  Future get(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  Map<String, dynamic>? patched;
  Object? patchError;
  @override
  Future patch(String path,
      {data,
      Map<String, dynamic>? queryParameters,
      bool isFormData = false}) async {
    patched = Map<String, dynamic>.from(data as Map);
    if (patchError != null) throw patchError!;
    return {};
  }

  @override
  Future delete(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

/// A "pull" that brings the configured ledger, like the server would after a setup.
class FakeSync extends SyncRepository {
  FakeSync(this.db);
  final AppDatabase db;
  int calls = 0;
  @override
  Future<Either<Failure, void>> sync() async {
    calls++;
    await ChangesApplier(db).apply({
      'ledgers': [
        {
          'id': 'l1',
          'deleted': false,
          'syncVersion': 9,
          'type': 'payments',
          'showTime': false,
          'configured': true
        },
      ],
    });
    return const Right(null);
  }

  @override
  Stream<bool> watchCaptureEnabled() => Stream.value(true);

  @override
  Stream<SyncProgress?> watchProgress() => const Stream.empty();
  @override
  Stream<int> watchPending() => const Stream.empty();
  @override
  Stream<SubscriptionAccess> watchAccess() => const Stream.empty();
  @override
  Future<int> pendingCount() async => 0;
  @override
  Future<List<RejectedFact>> rejectedFacts() async => [];
  @override
  Future<DateTime?> lastSyncAt() async => null;
}

void main() {
  late AppDatabase db;
  late FakeApi api;
  late FakeNetwork network;
  late FakeSync sync;
  late LedgerSetupRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.inMemory();
    api = FakeApi();
    network = FakeNetwork();
    sync = FakeSync(db);
    repo = LedgerSetupRepositoryImpl(
      networkInfo: network,
      remote: LedgerSetupRemoteDataSource(api),
      sync: sync,
      db: db,
    );
  });
  tearDown(() => db.close());

  Future<void> storeLedger({required bool configured}) =>
      ChangesApplier(db).apply({
        'ledgers': [
          {
            'id': 'l1',
            'deleted': false,
            'syncVersion': 1,
            'type': null,
            'showTime': false,
            'configured': configured
          },
        ],
      });

  test('the gate: unknown before the first sync, needs setup, then ready',
      () async {
    expect(await repo.gate(), LedgerGate.unknown);
    await storeLedger(configured: false);
    expect(await repo.gate(), LedgerGate.needsSetup);
    await storeLedger(configured: true);
    expect(await repo.gate(), LedgerGate.ready);
  });

  test(
      'the request lists every default column, sends a label only for a renamed one',
      () {
    final body = LedgerSetupRemoteDataSource.toRequest(const SetupDraft(
      type: LedgerType.payments,
      showTime: true,
      renamed: {'name': 'الزبون'},
      hidden: {'phone', 'note'},
      extra: ['رقم الطاولة'],
    ));
    expect(body['type'], 'payments');
    expect(body['showTime'], true);
    final columns = body['columns'] as List;
    expect(columns.map((c) => c['key']),
        ['name', 'phone', 'amount', 'channel', 'note', 'date']);
    expect(columns[0]['label'], {'ar': 'الزبون'});
    expect(columns[1].containsKey('label'), isFalse);
    expect(columns[1]['hidden'], true);
    expect(columns[2]['hidden'], false);
    expect(body['extra'], [
      {
        'label': {'ar': 'رقم الطاولة'}
      },
    ]);
  });

  test('a debts ledger has no channel column', () {
    final body = LedgerSetupRemoteDataSource.toRequest(const SetupDraft(
        type: LedgerType.debts,
        showTime: false,
        renamed: {},
        hidden: {},
        extra: []));
    expect((body['columns'] as List).map((c) => c['key']),
        isNot(contains('channel')));
  });

  test('setup sends, then pulls, and the ledger is ready', () async {
    await storeLedger(configured: false);
    final result = await repo.setup(const SetupDraft(
        type: LedgerType.payments,
        showTime: false,
        renamed: {},
        hidden: {},
        extra: []));
    expect(result.isRight(), isTrue);
    expect(api.body, isNotNull);
    expect(sync.calls, 1);
    expect(await repo.gate(), LedgerGate.ready);
  });

  test('an already locked ledger is not a failure: the phone just catches up',
      () async {
    api.error =
        ServerException(const ErrorModel(code: 'LEDGER_LOCKED', status: 409));
    final result = await repo.setup(const SetupDraft(
        type: LedgerType.payments,
        showTime: false,
        renamed: {},
        hidden: {},
        extra: []));
    expect(result.isRight(), isTrue);
    expect(sync.calls, 1);
  });

  test('invalid columns and no internet come back as codes', () async {
    api.error = ServerException(
        const ErrorModel(code: 'LEDGER_COLUMN_INVALID', status: 422));
    const draft = SetupDraft(
        type: LedgerType.payments,
        showTime: false,
        renamed: {},
        hidden: {},
        extra: []);
    expect((await repo.setup(draft)).fold((f) => f.code, (_) => ''),
        'LEDGER_COLUMN_INVALID');
    expect(sync.calls, 0);

    network.connected = false;
    expect((await repo.setup(draft)).fold((f) => f.code, (_) => ''),
        'NETWORK_ERROR');
  });

  group('the first-run setup', () {
    late LedgerSetupCubit cubit;
    setUp(() async {
      final state = SyncStateStore(db);
      await state
          .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'ILS', 'exponent': 2, 'enabled': true, 'symbol': '₪'},
        {'code': 'USD', 'exponent': 2, 'enabled': true, 'symbol': 'USD'},
      ]);
      await state.writeJson(SyncStateStore.settingsKey, {
        'currencies': ['USD']
      });
      final currencies = CurrenciesRepositoryImpl(
          db: db, state: state, api: api, networkInfo: network);
      cubit = LedgerSetupCubit(
        setupLedgerUseCase: SetupLedgerUseCase(repository: repo),
        saveOpeningCashUseCase: SaveOpeningCashUseCase(repository: currencies),
        watchCurrenciesUseCase: WatchCurrenciesUseCase(repository: currencies),
      );
    });
    tearDown(() => cubit.close());

    test('the cash typed per currency is saved, then the notebook is set up',
        () async {
      await storeLedger(configured: false);
      cubit.setOpening('ILS', '500.50');
      cubit.setOpening('USD', '');
      await cubit.submit();
      expect(cubit.state.done, isTrue);
      expect(api.patched, {
        'openingCash': {'ILS': 50050}
      });
      // every business gets the same notebook: no type to choose
      expect(api.body!['type'], 'payments');
    });

    test('nothing typed: no cash is sent, the notebook is still set up',
        () async {
      await storeLedger(configured: false);
      await cubit.submit();
      expect(cubit.state.done, isTrue);
      expect(api.patched, isNull);
    });

    test('a failed save keeps what was typed and does not set the notebook up',
        () async {
      api.patchError = ServerException(
          const ErrorModel(code: 'VALIDATION_FAILED', status: 400));
      cubit.setOpening('ILS', '100');
      await cubit.submit();
      expect(cubit.state.done, isFalse);
      expect(cubit.state.failureCode, 'VALIDATION_FAILED');
      expect(cubit.state.opening['ILS'], '100');
      expect(cubit.state.submitting, isFalse);
      expect(api.body, isNull);
    });
  });
}
