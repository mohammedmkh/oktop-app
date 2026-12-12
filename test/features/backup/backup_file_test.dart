import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_file.dart';

void main() {
  test('a full backup has every entry once: the server, plus what only the phone has',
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
}
