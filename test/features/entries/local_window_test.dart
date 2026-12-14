import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class FakeApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  final calls = <Map<String, dynamic>>[];
  Object? error;
  List<Map<String, dynamic>> data = [];
  int total = 0;

  @override
  Future get(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    calls.add(queryParameters ?? {});
    if (error != null) throw error!;
    return {
      'data': this.data,
      'meta': {
        'page': queryParameters!['page'],
        'pageSize': 50,
        'total': total
      },
    };
  }

  @override
  Future post(String path,
          {data,
          Map<String, dynamic>? queryParameters,
          bool isFormData = false}) =>
      throw UnimplementedError();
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

Map<String, dynamic> serverTx(String id, String date) => {
      'id': id,
      'businessDate': date,
      'counterpartyName': 'قديم',
      'counterpartyPhone': null,
      'amount': 12345,
      'currency': 'JOD',
      'status': 'confirmed',
      'entryKind': 'payment',
      'duplicateState': 'none',
    };

Map<String, dynamic> localTx(String id, String date,
        {String status = 'confirmed',
        int v = 5,
        String? captureId,
        String dup = 'none'}) =>
    {
      'id': id,
      'deleted': false,
      'syncVersion': v,
      'businessDate': date,
      'recordedAt': '${date}T10:00:00Z',
      'amount': 100,
      'currency': 'ILS',
      'status': status,
      'fields': {},
      'entryKind': 'payment',
      'source': 'manual',
      'captureId': captureId,
      'duplicateState': dup,
      'version': 1,
    };

void main() {
  final today = DateTime(2026, 10, 3);

  group('the local window', () {
    test(
        'the first day is today minus the window; that day is on the phone, the day before is not',
        () {
      final w = LocalWindow(days: 90, today: today);
      expect(w.firstDay, '2026-07-05');
      expect(w.isWithin('2026-07-05'), isTrue);
      expect(w.isWithin('2026-07-04'), isFalse);
      expect(w.isWithin('2026-10-03'), isTrue);
      expect(w.lastOlderDay, '2026-07-04');
    });

    test('a different window moves the line', () {
      final w = LocalWindow(days: 30, today: today);
      expect(w.firstDay, '2026-09-03');
      expect(w.isWithin('2026-09-02'), isFalse);
    });
  });

  group('reading old entries online', () {
    late AppDatabase db;
    late FakeApi api;
    late FakeNetwork network;
    late EntriesRepositoryImpl repo;

    setUp(() async {
      db = AppDatabase.inMemory();
      api = FakeApi();
      network = FakeNetwork();
      final state = SyncStateStore(db);
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'JOD', 'exponent': 3, 'enabled': true},
      ]);
      repo = EntriesRepositoryImpl(
          db: db,
          outbox: OutboxStore(db),
          state: state,
          limit: EntriesLimit(db, state),
          currenciesRepository: CurrenciesRepositoryImpl(
              db: db, state: state, api: api, networkInfo: network),
          api: api,
          networkInfo: network);
    });
    tearDown(() => db.close());

    test(
        'the request carries the range, the customer and the search; voided ones are left out',
        () async {
      api.data = [serverTx('o1', '2026-05-01')];
      api.total = 1;
      final r = await repo.fetchOnline(
          const EntryQuery(
              search: 'قديم',
              from: '2026-05-01',
              to: '2026-05-31',
              contactId: 'c1'),
          page: 2);
      final q = api.calls.single;
      expect(q['page'], 2);
      expect(q['sort'], '-businessDate');
      expect(q['q'], 'قديم');
      expect(q['filter[businessDate][gte]'], '2026-05-01');
      expect(q['filter[businessDate][lte]'], '2026-05-31');
      expect(q['filter[contactId]'], 'c1');
      expect(q['filter[status][in]'], 'unverified,confirmed,debt');
      final page = r.getOrElse(() => throw StateError('failed'));
      expect(page.items.single.amount, 12345);
      expect(page.items.single.exponent, 3);
      expect(page.total, 1);
    });

    test('what comes from the server is shown, not stored', () async {
      api.data = [serverTx('o1', '2026-05-01')];
      await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(await db.select(db.transactions).get(), isEmpty);
    });

    test('offline: a clear code, no request, nothing partial', () async {
      network.connected = false;
      final r = await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(r.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
      expect(api.calls, isEmpty);
    });

    test('a server error comes back as its code', () async {
      api.error =
          ServerException(const ErrorModel(code: 'RATE_LIMITED', status: 429));
      final r = await repo.fetchOnline(const EntryQuery(from: '2026-05-01'));
      expect(r.fold((f) => f.code, (_) => ''), 'RATE_LIMITED');
    });

    group('the list decides: phone or server', () {
      late EntriesListCubit cubit;
      setUp(() {
        cubit = EntriesListCubit(
          watchEntriesUseCase: WatchEntriesUseCase(repository: repo),
          getLocalWindowDaysUseCase:
              GetLocalWindowDaysUseCase(repository: repo),
          fetchOnlineEntriesUseCase:
              FetchOnlineEntriesUseCase(repository: repo),
          clock: () => today,
        );
      });
      tearDown(() => cubit.close());

      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 50));

      test('a range inside the window never touches the server', () async {
        await settle();
        cubit.setRange('2026-09-01', '2026-10-03');
        await settle();
        expect(cubit.state.online, isFalse);
        expect(api.calls, isEmpty);
      });

      test('a range that starts before the window is read online and not kept',
          () async {
        await settle();
        api.data = [serverTx('o1', '2026-05-01'), serverTx('o2', '2026-05-02')];
        api.total = 2;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.online, isTrue);
        expect(cubit.state.entries!.map((e) => e.id), ['o1', 'o2']);
        expect(cubit.state.failureCode, isNull);
        expect(await db.select(db.transactions).get(), isEmpty);
      });

      test(
          'offline and out of the window: it says so, with an empty list, never a partial one',
          () async {
        await settle();
        network.connected = false;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.online, isTrue);
        expect(cubit.state.failureCode, 'NETWORK_ERROR');
        expect(cubit.state.entries, isEmpty);

        network.connected = true;
        api.data = [serverTx('o1', '2026-05-01')];
        api.total = 1;
        cubit.retryOnline();
        await settle();
        expect(cubit.state.failureCode, isNull);
        expect(cubit.state.entries, hasLength(1));
      });

      test(
          'the next online page is added, and clearing the range goes back to the phone',
          () async {
        await settle();
        api.data = [serverTx('o1', '2026-05-01')];
        api.total = 2;
        cubit.setRange('2026-05-01', '2026-05-31');
        await settle();
        expect(cubit.state.mayHaveMore, isTrue);
        api.data = [serverTx('o2', '2026-05-02')];
        cubit.loadMore();
        await settle();
        expect(cubit.state.entries!.map((e) => e.id), ['o1', 'o2']);
        expect(api.calls.last['page'], 2);

        cubit.setRange(null, null);
        await settle();
        expect(cubit.state.online, isFalse);
      });
    });
  });
}
