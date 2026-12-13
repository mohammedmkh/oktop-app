import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/services/device_id_provider.dart';
import 'package:oktop_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:oktop_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryTokenStore implements TokenStore {
  String? access;
  String? refresh;
  @override
  Future<String?> get accessToken async => access;
  @override
  Future<String?> get refreshToken async => refresh;
  @override
  Future<void> save(
      {required String accessToken, required String refreshToken}) async {
    access = accessToken;
    refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class FakeApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  Object? loginError;
  Map<String, dynamic> loginReply = {};
  Map<String, dynamic>? lastLoginBody;
  var logoutCalls = 0;

  @override
  Future post(String path,
      {data,
      Map<String, dynamic>? queryParameters,
      bool isFormData = false}) async {
    if (path.endsWith('login')) {
      lastLoginBody = Map<String, dynamic>.from(data as Map);
      if (loginError != null) throw loginError!;
      return loginReply;
    }
    logoutCalls++;
    return null;
  }

  @override
  Future get(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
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

class FakeSync extends SyncRepository {
  int pending = 0;
  @override
  Future<Either<Failure, void>> sync() async => const Right(null);
  @override
  Stream<bool> watchCaptureEnabled() => Stream.value(true);

  @override
  Stream<SyncProgress?> watchProgress() => const Stream.empty();
  @override
  Stream<int> watchPending() => const Stream.empty();
  @override
  Stream<SubscriptionAccess> watchAccess() => const Stream.empty();
  @override
  Future<int> pendingCount() async => pending;
  @override
  Future<List<RejectedFact>> rejectedFacts() async => [];
  @override
  Future<DateTime?> lastSyncAt() async => null;
}

Map<String, dynamic> loginOk(String tenantId) => {
      'status': 'authenticated',
      'tokens': {
        'accessToken': 'A',
        'refreshToken': 'R',
        'tokenType': 'Bearer',
        'expiresIn': 900
      },
      'tenant': {'id': tenantId},
      'user': {'id': 'u1'},
    };

void main() {
  late AppDatabase db;
  late FakeApi api;
  late FakeNetwork network;
  late MemoryTokenStore tokens;
  late FakeSync sync;
  late SyncStateStore state;
  late AuthRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper();
    await cache.init();
    db = AppDatabase.inMemory();
    api = FakeApi();
    network = FakeNetwork();
    tokens = MemoryTokenStore();
    sync = FakeSync();
    state = SyncStateStore(db);
    repo = AuthRepositoryImpl(
      networkInfo: network,
      remote: AuthRemoteDataSource(api),
      tokens: tokens,
      deviceId: DeviceIdProvider(cache),
      syncState: state,
      sync: sync,
    );
  });
  tearDown(() => db.close());

  test('a good login saves the session and sends this phone as the device',
      () async {
    api.loginReply = loginOk('tn1');
    final result = await repo.login(email: '0590000100', password: 'x');
    expect(result.isRight(), isTrue);
    // a mobile number is accepted only under this key
    expect(api.lastLoginBody!['identifier'], '0590000100');
    expect(tokens.refresh, 'R');
    expect(await repo.hasSession(), isTrue);
    final device = api.lastLoginBody!['device'] as Map;
    expect(device['id'], isNotEmpty);
    expect(device['appVersion'], isNotEmpty);
  });

  test(
      'an easy password (digits only, like 12341234) goes to the server unchanged: the app judges nothing',
      () async {
    api.loginReply = loginOk('tn1');
    final result = await repo.login(email: 'a@b.c', password: '12341234');
    expect(result.isRight(), isTrue);
    expect(api.lastLoginBody!['password'], '12341234');
  });

  test('a wrong password returns the server code and saves nothing', () async {
    api.loginError = ServerException(
        const ErrorModel(code: 'INVALID_CREDENTIALS', status: 401));
    final result = await repo.login(email: 'a@b.c', password: 'bad');
    expect(result.fold((f) => f.code, (_) => ''), 'INVALID_CREDENTIALS');
    expect(await repo.hasSession(), isFalse);
  });

  test('login needs internet: no request, a network code', () async {
    network.connected = false;
    final result = await repo.login(email: 'a@b.c', password: 'x');
    expect(result.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
    expect(api.lastLoginBody, isNull);
  });

  test('several businesses are not supported yet and say so', () async {
    api.loginReply = {'status': 'tenant_selection_required'};
    final result = await repo.login(email: 'a@b.c', password: 'x');
    expect(result.fold((f) => f.code, (_) => ''), 'TENANT_SELECTION_REQUIRED');
    expect(await repo.hasSession(), isFalse);
  });

  test(
      'another business signing in erases the previous one\'s data, the same one keeps it',
      () async {
    await state.writeJson(SyncStateStore.tenantKey, {'id': 'tn1'});
    await state.setCursor(5);

    api.loginReply = loginOk('tn1');
    await repo.login(email: 'a@b.c', password: 'x');
    expect(await state.cursor, 5);

    // the previous business's unsent facts are never erased: the other business is refused (Z228)
    sync.pending = 1;
    api.loginReply = loginOk('tn2');
    final refused = await repo.login(email: 'a@b.c', password: 'x');
    expect(refused.fold((f) => f.code, (_) => ''), 'OTHER_BUSINESS_UNSENT');
    expect(await state.cursor, 5);

    sync.pending = 0;
    await repo.login(email: 'a@b.c', password: 'x');
    expect(await state.cursor, isNull);
  });

  test('logout keeps the notebook, unsent facts too; erasing is refused while any is unsent (Z228)',
      () async {
    tokens.refresh = 'R';
    await state.setCursor(5);
    sync.pending = 2;
    final erase = await repo.logout(erase: true);
    expect(erase.fold((f) => f.code, (_) => ''), 'UNSENT_DATA');
    expect(await repo.hasSession(), isTrue);

    final result = await repo.logout();
    expect(result.isRight(), isTrue);
    expect(await repo.hasSession(), isFalse);
    expect(await state.cursor, 5);
    expect(api.logoutCalls, 1);

    sync.pending = 0;
    tokens.refresh = 'R';
    await repo.logout(erase: true);
    expect(await state.cursor, isNull);
  });
}
