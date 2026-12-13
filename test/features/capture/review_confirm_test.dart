import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';

void main() {
  test('no read line is confirmed by itself, however sure the reading (Z231)',
      () {
    FieldReading<T> sure<T>(T? v) => FieldReading<T>(
        raw: null,
        confidence: 1,
        isUncertain: false,
        missing: v == null,
        value: v);
    final row = ReviewRow.fromResult(
      ResultRow(
        rowIndex: 0,
        state: ResultRowState.fresh,
        matchedTransactionId: null,
        selected: true,
        name: sure<String>(null),
        contactId: null,
        phone: sure<String>(null),
        amount: sure<int>(500),
        currency: 'ILS',
        channel: sure(null),
        status: sure(null),
        note: sure<String>(null),
        rowConfidence: 1,
        isUncertain: false,
      ),
      pageDate: '2026-12-13',
    );
    expect(row.confirmed, isFalse);
    expect(row.awaitsConfirmation(debts: false), isTrue);
  });
}
