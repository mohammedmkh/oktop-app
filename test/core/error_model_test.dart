import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/error_model.dart';

DioException dioError(DioExceptionType type,
        {Response? response, String? message}) =>
    DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: type,
      response: response,
      message: message,
    );

Response problem(int status, Object? body) => Response(
    requestOptions: RequestOptions(path: '/x'), statusCode: status, data: body);

void main() {
  group('a problem response from the backend (RFC 9457)', () {
    test('keeps the stable code, the status and the request id', () {
      final e = ErrorModel.fromDioException(dioError(
        DioExceptionType.badResponse,
        response: problem(401, {
          'type': 'urn:saas:error:INVALID_CREDENTIALS',
          'title': 'Invalid email or password',
          'status': 401,
          'code': 'INVALID_CREDENTIALS',
          'requestId': 'abc-1',
        }),
      ));
      expect(e.code, 'INVALID_CREDENTIALS');
      expect(e.status, 401);
      expect(e.requestId, 'abc-1');
      expect(e.detail, 'Invalid email or password');
    });

    test('reads the field errors of a validation failure', () {
      final e = ErrorModel.fromDioException(dioError(
        DioExceptionType.badResponse,
        response: problem(400, {
          'status': 400,
          'code': 'VALIDATION_FAILED',
          'errors': [
            {
              'field': 'fields.col_x',
              'code': 'unknown_column',
              'message': 'no such column'
            },
          ],
        }),
      ));
      expect(e.code, 'VALIDATION_FAILED');
      expect(e.errors.single.field, 'fields.col_x');
      expect(e.errors.single.code, 'unknown_column');
    });

    test('keeps the extra members of a code (a plan limit)', () {
      final e = ErrorModel.fromDioException(dioError(
        DioExceptionType.badResponse,
        response: problem(403, {
          'status': 403,
          'code': 'LIMIT_EXCEEDED',
          'key': 'capture_pages_monthly',
          'limit': 30,
          'used': 30,
        }),
      ));
      expect(e.extensions,
          {'key': 'capture_pages_monthly', 'limit': 30, 'used': 30});
    });

    test('becomes a Failure with the same code and details', () {
      final f = ErrorModel.fromDioException(dioError(
        DioExceptionType.badResponse,
        response: problem(409, {
          'status': 409,
          'code': 'LEDGER_LOCKED',
          'detail': 'already set up'
        }),
      )).toFailure();
      expect(f.code, 'LEDGER_LOCKED');
      expect(f.status, 409);
      expect(f.errMessage, 'already set up');
      expect(f.isNetwork, isFalse);
    });
  });

  group('failures with no body from the server', () {
    test('no connection and a bad certificate are NETWORK_ERROR', () {
      for (final t in [
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate
      ]) {
        final e = ErrorModel.fromDioException(dioError(t));
        expect(e.code, 'NETWORK_ERROR');
        expect(e.toFailure().isNetwork, isTrue);
      }
    });

    test('every kind of timeout is TIMEOUT', () {
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(ErrorModel.fromDioException(dioError(t)).code, 'TIMEOUT');
      }
    });

    test('a cancelled request is CANCELLED', () {
      expect(
          ErrorModel.fromDioException(dioError(DioExceptionType.cancel)).code,
          'CANCELLED');
    });

    test(
        'an answer that is not a problem (a proxy page) is UNKNOWN, with its status',
        () {
      final e = ErrorModel.fromDioException(dioError(
        DioExceptionType.badResponse,
        response: problem(502, '<html>Bad gateway</html>'),
      ));
      expect(e.code, 'UNKNOWN');
      expect(e.status, 502);
      expect(e.detail, contains('Bad gateway'));
    });

    test('a connection error never crashes for lack of a response (it used to)',
        () {
      expect(
        () => ErrorModel.fromDioException(
            dioError(DioExceptionType.connectionError, message: 'x')),
        returnsNormally,
      );
    });
  });
}
