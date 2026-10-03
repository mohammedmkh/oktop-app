import 'package:dio/dio.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/services/session_events.dart';

/// Adds the access token to every request and renews it when the server says it expired.
///
/// The refresh token is **single use**: using it twice ends the whole session (theft protection). So only one
/// refresh may ever run at a time. This is a [QueuedInterceptor]: errors are handled one after the other, and a
/// request that failed with an old token finds the new one already saved and simply retries, without a second
/// refresh. [plain] is a Dio *without* this interceptor, used to refresh and to retry (the queue is blocked
/// while an error is being handled, so the same Dio would wait for itself).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(
      {required this.tokens, required this.plain, required this.session});

  final TokenStore tokens;
  final Dio plain;
  final SessionEvents session;

  /// Calls that are made without a session: they get no `Authorization`, and a 401 on them is a wrong answer, not
  /// an expired token.
  static const _public = {EndPoints.login, EndPoints.refresh};

  bool _isPublic(RequestOptions o) => _public.any((p) => o.path.endsWith(p));

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = _isPublic(options) ? null : await tokens.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _isPublic(options) ||
        !_isExpiredToken(err)) {
      return handler.next(err);
    }

    // another request already renewed the token while this one was in flight: just retry with the new one
    final current = await tokens.accessToken;
    final sent = options.headers['Authorization'];
    if (current != null && sent != 'Bearer $current') {
      return _retry(options, current, err, handler);
    }

    final renewed = await _refresh();
    switch (renewed) {
      case _Refresh.ok:
        return _retry(options, (await tokens.accessToken)!, err, handler);
      case _Refresh.refused:
        await tokens.clear();
        session.notifyExpired();
        return handler.next(err);
      case _Refresh.offline:
        // no connection is not a reason to sign the vendor out
        return handler.next(err);
    }
  }

  /// A 401 that means "the access token expired" (the server's `UNAUTHENTICATED`), not a revoked phone
  /// (`DEVICE_REVOKED`), which no refresh can fix.
  bool _isExpiredToken(DioException err) {
    final data = err.response?.data;
    final code = data is Map ? data['code'] : null;
    return code == null || code == 'UNAUTHENTICATED';
  }

  Future<_Refresh> _refresh() async {
    final refreshToken = await tokens.refreshToken;
    if (refreshToken == null) return _Refresh.refused;
    try {
      final res = await plain
          .post(EndPoints.refresh, data: {'refreshToken': refreshToken});
      final pair = (res.data as Map)['tokens'] as Map;
      await tokens.save(
        accessToken: pair['accessToken'] as String,
        refreshToken: pair['refreshToken'] as String,
      );
      return _Refresh.ok;
    } on DioException catch (e) {
      return ErrorModel.fromDioException(e).toFailure().isNetwork
          ? _Refresh.offline
          : _Refresh.refused;
    }
  }

  Future<void> _retry(
    RequestOptions options,
    String token,
    DioException original,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final retried = await plain.fetch<dynamic>(
        options..headers['Authorization'] = 'Bearer $token',
      );
      handler.resolve(retried);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

enum _Refresh { ok, refused, offline }
