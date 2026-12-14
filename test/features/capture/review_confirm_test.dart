import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';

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
        name: sure<String>('أبو أحمد'),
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
      known: const [],
    );
    expect(row.confirmed, isFalse);
    expect(row.awaitsConfirmation(debts: false), isTrue);
    // deleted: out of the save, and nothing waits for it
    expect(row.edit(selected: false).awaitsConfirmation(debts: false), isFalse);
  });

  test('a customer the server linked under another name is only offered', () {
    FieldReading<T> read<T>(T? v) => FieldReading<T>(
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
        name: read<String>('ابراهيم ابو عمر'),
        contactId: 'c1',
        phone: read<String>(null),
        amount: read<int>(500),
        currency: 'ILS',
        channel: read(null),
        status: read(null),
        note: read<String>(null),
        rowConfidence: 1,
        isUncertain: false,
      ),
      pageDate: '2026-12-13',
      known: const [KnownContact(id: 'c1', name: 'إبراهيم أبو سالم')],
    );
    expect(row.contactId, isNull);
    expect(row.candidates, ['c1']);
    // and typing something close to their name lists them
    expect(
        ContactMatcher.similar(
                const [KnownContact(id: 'c1', name: 'إبراهيم أبو سالم')],
                'ابراهيم ابو عم')
            .map((c) => c.id),
        ['c1']);
  });
}
