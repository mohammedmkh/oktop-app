import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/l10n/app_localizations_ar.dart';

void main() {
  final t = AppLocalizationsAr();

  test('a phone registered to another account has its own message', () {
    final f = Failure(
      code: 'VALIDATION_FAILED',
      errors: [
        const FieldError(
            field: 'device.id', code: 'device_id_taken', message: 'in use')
      ],
    );
    expect(t.failureText(f), t.errDeviceTaken);
  });

  test(
      'an unknown failure shows a short reference to find it in the backend log',
      () {
    final f = Failure(
        code: 'UNKNOWN', requestId: '5e40f0e1-401e-4da0-b159-7484d9466cab');
    expect(t.failureText(f), '${t.errGeneric} (5e40f0e1)');
    expect(t.failureText(Failure(code: 'UNKNOWN')), t.errGeneric);
  });

  test('a known failure shows no reference', () {
    expect(
        t.failureText(
            Failure(code: 'NETWORK_ERROR', requestId: '12345678-aaaa')),
        t.errNetwork);
  });
}
