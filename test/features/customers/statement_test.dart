import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/customers/data/statement_repository_impl.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';
import 'package:oktop_app/features/customers/domain/logic/statement.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  EntryItem entry(String date, String kind, int amount) => EntryItem(
      id: '$date$kind$amount',
      businessDate: date,
      name: '',
      phone: '',
      amount: amount,
      currency: 'ILS',
      exponent: 2,
      status: 'confirmed',
      entryKind: kind,
      isDuplicateSuspected: false,
      note: '',
      recordedAt: '${date}T10:00:00Z');

  test(
      'the statement opens with what was owed before, and stops at its last day',
      () async {
    final statement = buildStatement(
      balances: const [
        CurrencyAmount(currency: 'ILS', amount: 100000, exponent: 2)
      ],
      entries: [
        entry('2026-10-01', 'debt',
            7000), // before the period: part of the opening
        entry('2026-11-20', 'debt', 5000),
        entry('2026-11-25', 'repayment', 2000),
        entry('2026-12-10', 'debt',
            4000), // after the period: not listed, but walked back over
      ],
      from: '2026-11-12',
      to: '2026-11-30',
    ).single;
    expect(statement.opening, 93000);
    expect(statement.rows.map((r) => r.balance), [98000, 96000]);
    expect(statement.closing, 96000);

    final bytes = await StatementRepositoryImpl.build(StatementDocument(
      business: 'بقالة التجربة',
      personName: 'محمود زقوت',
      personPhone: '0591000000',
      issuedOn: '2026-12-12',
      labels: const StatementLabels(
          title: 'كشف حساب',
          issued: 'تاريخ الإصدار: 2026-12-12',
          person: 'الزبون',
          period: 'المدة',
          periodText: 'من 2026-11-12 إلى 2026-11-30',
          date: 'التاريخ',
          description: 'البيان',
          debt: 'دين',
          paid: 'سدّد',
          balance: 'الرصيد',
          debtWord: 'أخذ بالدين',
          paidWord: 'سدّد',
          opening: 'رصيد سابق (كل ما قبله)',
          total: 'مجموع المدة',
          due: 'المطلوب من الزبون حتى 2026-11-30',
          credit: 'رصيد للزبون',
          footer: 'صدر من تطبيق زاده-دفتر'),
      currencies: [statement],
    ));
    expect(bytes, isNotEmpty);
    final out = Platform.environment['STATEMENT_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });
}
