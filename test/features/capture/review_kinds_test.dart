import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/data/models/capture_result_model.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/logic/commit_plan.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';

Map<String, dynamic> cell(Object? value,
        {bool uncertain = false, bool missing = false, Map<String, Object?>? extra}) =>
    {
      'raw': value is String ? value : null,
      'value': value,
      'confidence': 0.95,
      'isUncertain': uncertain,
      'missing': missing,
      ...?extra,
    };

/// One row of the server's result, with the kind the reading gave it.
Map<String, dynamic> resultRow(int i,
        {String? kind,
        String? kindWord,
        String? name,
        int? amount = 1000,
        bool kindUncertain = false}) =>
    {
      'rowIndex': i,
      'state': 'new',
      'matchedTransactionId': null,
      'selected': true,
      'crossedOut': false,
      'fields': {
        'name': cell(name, missing: name == null, extra: {'contactId': null}),
        'phone': cell(null, missing: true),
        'amount': cell(amount,
            missing: amount == null, extra: {'currency': 'ILS'}),
        'channel': cell(null, missing: true),
        'status': cell('confirmed'),
        'note': cell(null, missing: true),
        if (kind != null)
          'kind': {
            'raw': kindWord,
            'value': kind,
            'confidence': 0.95,
            'isUncertain': kindUncertain,
            'missing': kindWord == null,
          },
      },
      'rowConfidence': 0.9,
      'isUncertain': false,
      'isDuplicate': false,
      'duplicateCandidates': <Object>[],
    };

Map<String, dynamic> page(List<Map<String, dynamic>> rows) => {
      'captureId': 'cap1',
      'businessDate': '2026-10-01',
      'status': 'ready',
      'instructionsVersion': 'v3',
      'page': {
        'kind': 'new',
        'continuation': null,
        'warnings': <Object>[],
        'suggestedDate': null,
        'total': null,
      },
      'rows': rows,
    };

ReviewRow review(Map<String, dynamic> row) => ReviewRow.fromResult(
    CaptureResultModel.fromJson(page([row])).rows.single,
    pageDate: '2026-10-01');

void main() {
  group('reading the kind of a line', () {
    test('every kind is read; a page without it is plain cash income', () {
      final result = CaptureResultModel.fromJson(page([
        resultRow(0, kind: 'payment'),
        resultRow(1, kind: 'expense', kindWord: 'مصروف'),
        resultRow(2, kind: 'debt', kindWord: 'دين على', name: 'محمد'),
        resultRow(3, kind: 'repayment', kindWord: 'سداد من', name: 'محمد'),
        resultRow(4), // an older result: no kind at all
      ]));
      expect(result.rows.map((r) => r.kind.value),
          ['payment', 'expense', 'debt', 'repayment', 'payment']);
      expect(result.rows[1].kind.raw, 'مصروف');
    });

    test('plain, sure cash income is already confirmed; every other kind waits for a tap',
        () {
      expect(review(resultRow(0, kind: 'payment')).confirmed, isTrue);
      expect(review(resultRow(0)).confirmed, isTrue);
      expect(review(resultRow(0, kind: 'expense', kindWord: 'مصروف')).confirmed,
          isFalse);
      expect(
          review(resultRow(0, kind: 'debt', kindWord: 'دين', name: 'م')).confirmed,
          isFalse);
      // a line with no amount, or a kind the reading doubts, also waits
      expect(review(resultRow(0, kind: 'payment', amount: null)).confirmed,
          isFalse);
      expect(
          review(resultRow(0,
                  kind: 'payment', kindWord: 'سلف', kindUncertain: true))
              .confirmed,
          isFalse);
    });

    test('a debt or a repayment needs a customer; an expense does not', () {
      final debt = review(resultRow(0, kind: 'debt', kindWord: 'دين'));
      expect(debt.needsCustomer, isTrue);
      expect(debt.canSave(debts: false), isFalse);
      expect(debt.edit(name: 'محمد').canSave(debts: false), isTrue);
      final expense = review(resultRow(0, kind: 'expense', kindWord: 'مصروف'));
      expect(expense.needsCustomer, isFalse);
      expect(expense.canSave(debts: false), isTrue);
    });

    test('moving a line to another destination asks for the confirmation again',
        () {
      var r = review(resultRow(0, kind: 'payment')).edit(name: 'x');
      expect(r.confirmed, isTrue);
      r = r.edit(kind: 'expense');
      expect(r.kind, 'expense');
      expect(r.confirmed, isFalse);
      r = r.edit(confirmed: true);
      expect(r.confirmed, isTrue);
      expect(r.edit(selected: false).confirmed, isTrue); // switching off is not a change
    });

    test('picking a suggested customer fills the line and keeps its id', () {
      final r = review(resultRow(0, kind: 'debt', kindWord: 'دين', name: 'محمد'))
          .edit(name: 'محمد مخيمر', phone: '0599', contactId: 'c9');
      expect(r.contactId, 'c9');
      expect(r.name, 'محمد مخيمر');
      // typing another name drops it
      expect(r.edit(name: 'غيره').contactId, isNull);
    });
  });

  group('saving the kinds', () {
    var n = 0;
    String id() => 'id${++n}';
    setUp(() => n = 0);

    ReviewRow line(int i, String kind,
            {String name = '', bool confirmed = true, String? contactId}) =>
        ReviewRow(
          rowIndex: i,
          state: ResultRowState.fresh,
          matchedTransactionId: null,
          selected: true,
          name: name,
          contactId: contactId,
          phone: '',
          amount: 1000,
          currency: 'ILS',
          channelId: 'ch1',
          status: 'unverified',
          note: 'كهرباء',
          businessDate: '2026-10-01',
          doubtful: const {},
          kind: kind,
          confirmed: confirmed,
        );

    CommitPlan plan(List<ReviewRow> rows,
            {bool debts = false, List<KnownContact> known = const []}) =>
        CommitPlan.build(
          captureId: 'cap1',
          rows: rows,
          debts: debts,
          defaultCurrency: 'ILS',
          knownContacts: known,
          now: DateTime.utc(2026, 10, 3),
          newId: id,
        );

    test('cash income keeps its channel and status; an expense is confirmed and has neither a channel nor a customer',
        () {
      final p = plan([line(0, 'payment'), line(1, 'expense')]);
      final income = p.transactions[0];
      final expense = p.transactions[1];
      expect(income.containsKey('entryKind'), isFalse);
      expect(income['channelId'], 'ch1');
      expect(income['status'], 'unverified');
      expect(expense['entryKind'], 'expense');
      expect(expense.containsKey('channelId'), isFalse);
      expect(expense['status'], 'confirmed');
      expect(expense['contactId'], isNull);
      expect(p.contacts, isEmpty);
    });

    test('a debt and its repayment share one customer, made once when it is new',
        () {
      final p = plan([
        line(0, 'debt', name: 'محمد مخيمر'),
        line(1, 'repayment', name: 'محمد مخيمر'),
      ]);
      expect(p.contacts, hasLength(1));
      expect(p.transactions.map((t) => t['entryKind']), ['debt', 'repayment']);
      expect(p.transactions[0]['contactId'], p.contacts.single['id']);
      expect(p.transactions[1]['contactId'], p.contacts.single['id']);
      expect(p.transactions.every((t) => t['status'] == 'confirmed'), isTrue);
    });

    test('a known customer is reused, and the page commit lists the kind saved',
        () {
      final p = plan(
        [line(0, 'debt', name: 'محمد مخيمر', contactId: 'c1')],
        known: [const KnownContact(id: 'c1', name: 'محمد مخيمر', phone: null)],
      );
      expect(p.contacts, isEmpty);
      expect(p.transactions.single['contactId'], 'c1');
      final rows = (p.commit['rows'] as List).cast<Map<String, dynamic>>();
      expect((rows.single['final'] as Map)['entryKind'], 'debt');
    });

    test('a line that still waits for its confirmation is not saved', () {
      final p = plan([line(0, 'expense', confirmed: false), line(1, 'payment')]);
      expect(p.transactions.map((t) => t['captureRowIndex']), [1]);
    });

    test('the old debts notebook: a plain line is a debt, an explicit repayment stays one',
        () {
      final p = plan([
        line(0, 'payment', name: 'سلمى'),
        line(1, 'repayment', name: 'سلمى'),
      ], debts: true);
      expect(p.transactions.map((t) => t['entryKind']), ['debt', 'repayment']);
    });
  });
}
