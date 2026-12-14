import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_sheets.dart';
import 'package:oktop_app/features/backup/domain/logic/xlsx_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_file.dart';

void main() {
  test(
      'a full backup has every entry once: the server, plus what only the phone has',
      () {
    final all = BackupFile.merge([
      {'id': 'old'},
      {'id': 'both'},
    ], [
      {'id': 'both'},
      {'id': 'unsent'},
    ]);
    expect(all.map((r) => r['id']), ['old', 'both', 'unsent']);
  });

  test(
      'the backup keeps every unsent fact with its phone-made id, so a restore can only add',
      () {
    final doc = BackupFile.build(
      exportedAt: DateTime.utc(2026, 12, 11, 9),
      business: {'name': 'محل'},
      contacts: [
        {'id': 'c1', 'name': 'أبو أحمد'}
      ],
      transactions: const [],
      unsent: [
        {
          'kind': 'transaction',
          'payload': {'id': 't1', 'amount': 5000},
          'state': 'pending'
        }
      ],
    );
    expect(doc['format'], BackupFile.format);
    expect(doc['exportedAt'], '2026-12-11T09:00:00.000Z');
    expect((doc['unsent'] as List).single['payload'],
        {'id': 't1', 'amount': 5000});
    expect(BackupFile.fileName(DateTime(2026, 3, 4)),
        'zadah-daftar-2026-03-04.json');
  });

  test('the Excel copy: exact amounts, no debts of a deleted person', () {
    Map<String, dynamic> entry(String id, String contact, String note) => {
          'id': id,
          'businessDate': '2026-12-14',
          'contactId': contact,
          'entryKind': 'debt',
          'amount': 15050,
          'currency': 'ILS',
          'status': 'confirmed',
          'note': note,
        };
    final bytes = XlsxFile.build(BackupSheets.build(
      people: [
        (
          id: 'a',
          name: 'أبو <أحمد>',
          phone: '059',
          trader: false,
          balances: {'ILS': 15050}
        )
      ],
      entries: [entry('1', 'a', 'kept'), entry('2', 'gone', 'hidden')],
      exponents: {'ILS': 2},
    ));
    final parts = {
      for (final f in ZipDecoder().decodeBytes(bytes).files)
        f.name: utf8.decode(f.content as List<int>)
    };
    expect(parts['xl/worksheets/sheet1.xml'],
        allOf(contains('<c r="D2"><v>150.50</v></c>'), contains('أبو &lt;أحمد&gt;')));
    expect(parts['xl/worksheets/sheet2.xml'],
        allOf(contains('kept'), isNot(contains('hidden'))));
  });
}

