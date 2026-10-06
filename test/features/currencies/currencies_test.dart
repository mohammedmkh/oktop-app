import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/currencies/domain/usecases/currencies_usecases.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _Network implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class _Api implements ApiConsumer {
  Object? putBody;
  Object? error;
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) async {
    putBody = data;
    if (error != null) throw error!;
    return {};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late SyncStateStore state;
  late _Api api;
  late _Network network;
  late CurrenciesRepositoryImpl repo;

  setUp(() async {
    db = AppDatabase.inMemory();
    state = SyncStateStore(db);
    api = _Api();
    network = _Network();
    repo = CurrenciesRepositoryImpl(
        db: db, state: state, api: api, networkInfo: network);
    await state
        .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
    await state.writeJson(SyncStateStore.currenciesKey, [
      {'code': 'ILS', 'symbol': 'S', 'exponent': 2, 'enabled': true},
      {'code': 'USD', 'symbol': 'D', 'exponent': 2, 'enabled': true},
      {'code': 'JOD', 'symbol': 'JD', 'exponent': 3, 'enabled': true},
      {'code': 'EUR', 'symbol': 'E', 'exponent': 2, 'enabled': true},
      {'code': 'GBP', 'symbol': 'P', 'exponent': 2, 'enabled': false},
    ]);
  });
  tearDown(() => db.close());

  test('the default comes first, the others follow, a disabled one is not offered',
      () async {
    await state.writeJson(SyncStateStore.settingsKey, {
      'currencies': ['USD']
    });
    final s = await repo.read();
    expect(s.chosen, ['ILS', 'USD']);
    expect(s.defaultCode, 'ILS');
    expect(s.several, isTrue);
    expect(s.available.map((c) => c.code), ['ILS', 'USD', 'JOD', 'EUR']);
    expect(s.exponentOf('JOD'), 3);
  });

  test('saving sends the default and the list, then the phone follows',
      () async {
    expect((await repo.save(['USD', 'ILS'])).isRight(), isTrue);
    expect(api.putBody, {
      'default': 'USD',
      'currencies': ['USD', 'ILS']
    });
    expect((await repo.read()).chosen, ['USD', 'ILS']);
  });

  test('more than three, none, or no internet are refused without calling',
      () async {
    expect((await repo.save(['ILS', 'USD', 'JOD', 'EUR'])).isLeft(), isTrue);
    expect((await repo.save([])).isLeft(), isTrue);
    network.connected = false;
    final offline = await repo.save(['ILS']);
    expect(offline.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
    expect(api.putBody, isNull);
  });

  test('a server refusal comes back as its code and changes nothing', () async {
    api.error = ServerException(
        const ErrorModel(code: 'CURRENCY_NOT_ENABLED', status: 422));
    final r = await repo.save(['ILS', 'GBP']);
    expect(r.fold((f) => f.code, (_) => ''), 'CURRENCY_NOT_ENABLED');
    expect((await repo.read()).chosen, ['ILS']);
  });

  group('the picker', () {
    late CurrenciesCubit cubit;
    setUp(() async {
      cubit = CurrenciesCubit(
        watchCurrenciesUseCase: WatchCurrenciesUseCase(repository: repo),
        saveCurrenciesUseCase: SaveCurrenciesUseCase(repository: repo),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    tearDown(() => cubit.close());

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 30));

    test('up to three; the default cannot be removed; another can become the default',
        () async {
      await cubit.toggle('USD');
      await cubit.toggle('JOD');
      await settle();
      expect(cubit.state.settings!.chosen, ['ILS', 'USD', 'JOD']);
      await cubit.toggle('EUR'); // a fourth
      await settle();
      expect(cubit.state.settings!.chosen, hasLength(3));
      await cubit.toggle('ILS'); // the default stays
      await settle();
      expect(cubit.state.settings!.chosen.first, 'ILS');
      await cubit.makeDefault('JOD');
      await settle();
      expect(cubit.state.settings!.chosen.first, 'JOD');
      await cubit.toggle('ILS'); // no longer the default: it can go
      await settle();
      expect(cubit.state.settings!.chosen, ['JOD', 'USD']);
    });
  });
}
