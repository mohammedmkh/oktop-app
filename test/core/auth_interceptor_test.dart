import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/api/auth_interceptor.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/services/session_events.dart';

class MemoryTokenStore implements TokenStore {
  String? access;
  String? refresh;

  MemoryTokenStore({this.access, this.refresh});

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

/// A tiny fake of the backend: it knows which access token is valid, and a refresh token works only once.
class FakeBackend implements HttpClientAdapter {
  String validAccess = 'A2';
  String validRefresh = 'R1';
  var refreshCalls = 0;
  var refreshBehaviour = 'ok'; // ok | refused | offline
  final seen = <String>[]; // the Authorization header of each protected call
  bool revoked = false;

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (options.path.endsWith('v1/auth/refresh')) {
      refreshCalls++;
      if (refreshBehaviour == 'offline') {
        throw DioException(
            requestOptions: options, type: DioExceptionType.connectionError);
      }
      final token = (options.data as Map)['refreshToken'];
      if (refreshBehaviour == 'refused' || token != validRefresh) {
        return _json(401, {'status': 401, 'code': 'UNAUTHENTICATED'});
      }
      validRefresh = 'R2'; // single use: the old one is dead now
      return _json(200, {
        'tokens': {
          'accessToken': validAccess,
          'refreshToken': 'R2',
          'tokenType': 'Bearer',
          'expiresIn': 900
        },
      });
    }
    if (options.path.endsWith('v1/auth/login')) {
      return _json(401, {'status': 401, 'code': 'INVALID_CREDENTIALS'});
    }
    final auth = options.headers['Authorization'] as String?;
    seen.add(auth ?? '(none)');
    if (revoked) return _json(401, {'status': 401, 'code': 'DEVICE_REVOKED'});
    if (auth == 'Bearer $validAccess') {
      return _json(200, {'ok': true, 'path': options.path});
    }
    return _json(401, {'status': 401, 'code': 'UNAUTHENTICATED'});
  }

  @override
  void close({bool force = false}) {}
}

class Setup {
  Setup({String? access = 'A1', String? refresh = 'R1'})
      : store = MemoryTokenStore(access: access, refresh: refresh) {
    final plain = Dio(BaseOptions(baseUrl: 'http://x/'))
      ..httpClientAdapter = backend;
    dio = Dio(BaseOptions(baseUrl: 'http://x/'))
      ..httpClientAdapter = backend
      ..interceptors
          .add(AuthInterceptor(tokens: store, plain: plain, session: session));
    session.expired.listen((_) => expiredSignals++);
  }

  final backend = FakeBackend();
  final MemoryTokenStore store;
  final session = SessionEvents();
  late final Dio dio;
  var expiredSignals = 0;
}

void main() {
  test('adds the access token to a request', () async {
    final s = Setup(access: 'A2');
    final res = await s.dio.get('v1/transactions');
    expect(res.statusCode, 200);
    expect(s.backend.seen, ['Bearer A2']);
  });

  test(
      'ten requests that all fail with the expired token cause exactly one refresh, and all succeed',
      () async {
    final s = Setup();
    final results =
        await Future.wait(List.generate(10, (i) => s.dio.get('v1/things/$i')));
    expect(results.every((r) => r.statusCode == 200), isTrue);
    expect(s.backend.refreshCalls,
        1); // a second use of the single-use refresh token would end the session
    expect(s.store.access, 'A2');
    expect(s.store.refresh, 'R2');
    expect(s.expiredSignals, 0);
  });

  test(
      'a refused refresh signs the vendor out once and the request fails as it did',
      () async {
    final s = Setup();
    s.backend.refreshBehaviour = 'refused';
    await expectLater(
      Future.wait([s.dio.get('v1/a'), s.dio.get('v1/b'), s.dio.get('v1/c')]),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(s.store.access, isNull);
    expect(s.store.refresh, isNull);
    expect(s.expiredSignals, greaterThanOrEqualTo(1));
  });

  test('having no internet while refreshing keeps the session', () async {
    final s = Setup();
    s.backend.refreshBehaviour = 'offline';
    await expectLater(s.dio.get('v1/a'), throwsA(isA<DioException>()));
    expect(s.store.access, 'A1');
    expect(s.store.refresh, 'R1');
    expect(s.expiredSignals, 0);
  });

  test('a revoked phone is not refreshed (no refresh can fix it)', () async {
    final s = Setup(access: 'A2');
    s.backend.revoked = true;
    await expectLater(
      s.dio.get('v1/a'),
      throwsA(isA<DioException>()
          .having((e) => e.response?.data['code'], 'code', 'DEVICE_REVOKED')),
    );
    expect(s.backend.refreshCalls, 0);
    expect(s.store.access, 'A2');
  });

  test(
      'login is public: no Authorization header, and a wrong password does not trigger a refresh',
      () async {
    final s = Setup();
    await expectLater(
      s.dio.post('v1/auth/login', data: {'email': 'a', 'password': 'b'}),
      throwsA(isA<DioException>().having(
          (e) => e.response?.data['code'], 'code', 'INVALID_CREDENTIALS')),
    );
    expect(s.backend.refreshCalls, 0);
    expect(s.backend.seen,
        isEmpty); // the login call never went through the protected branch
  });

  test(
      'with no token at all the request is sent without a header, and a 401 signs out cleanly',
      () async {
    final s = Setup(access: null, refresh: null);
    await expectLater(s.dio.get('v1/a'), throwsA(isA<DioException>()));
    expect(s.backend.seen, ['(none)']);
    expect(s.backend.refreshCalls, 0);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(s.expiredSignals, 1);
  });
}
