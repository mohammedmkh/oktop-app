import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/failure.dart';

void main() {
  test('a page refused for the daily limit is told apart from the monthly one',
      () {
    expect(
      Failure(
          code: 'LIMIT_EXCEEDED',
          extensions: {'key': 'capture_pages_daily'}).pageCode,
      'LIMIT_DAILY',
    );
    expect(
      Failure(
          code: 'LIMIT_EXCEEDED',
          extensions: {'key': 'capture_pages_monthly'}).pageCode,
      'LIMIT_EXCEEDED',
    );
    expect(Failure(code: 'NETWORK_ERROR').pageCode, 'NETWORK_ERROR');
  });
}
