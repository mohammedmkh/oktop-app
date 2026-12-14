import 'package:oktop_app/features/backup/domain/logic/xlsx_file.dart';

/// The Excel copy, for a person to read: who owes what, and every movement. What the app does not show is not in it
/// either (a deleted person's debts, cancelled and refused entries).
abstract class BackupSheets {
  static List<XlsxSheet> build({
    /// The people: `name`, `phone`, `trader`, `balances` (currency → minor units).
    required List<
            ({
              String id,
              String name,
              String phone,
              bool trader,
              Map<String, int> balances
            })>
        people,

    /// Entry rows as the backup holds them (`id`, `businessDate`, `contactId`, `counterpartyName`, `entryKind`,
    /// `amount`, `currency`, `status`, `note`).
    required List<Map<String, dynamic>> entries,
    required Map<String, int> exponents,
    Set<String> refused = const {},
  }) {
    final byId = {for (final p in people) p.id: p};
    XlsxNumber money(int minor, String currency) =>
        XlsxNumber.money(minor, exponents[currency] ?? 2);
    final sorted = [...entries]..sort((a, b) =>
        '${a['businessDate']}${a['recordedAt']}'
            .compareTo('${b['businessDate']}${b['recordedAt']}'));
    return [
      XlsxSheet('الأشخاص', [
        ['الاسم', 'الجوال', 'النوع', 'الرصيد', 'العملة'],
        for (final p in people)
          for (final b in p.balances.isEmpty
              ? const [MapEntry('', 0)]
              : p.balances.entries)
            [
              p.name,
              p.phone,
              p.trader ? 'تاجر' : 'زبون',
              money(b.value, b.key),
              b.key,
            ],
      ]),
      XlsxSheet('الحركات', [
        ['التاريخ', 'الاسم', 'النوع', 'المبلغ', 'العملة', 'ملاحظة'],
        for (final e in sorted)
          if (e['status'] != 'void' &&
              !refused.contains(e['id']) &&
              !(e['entryKind'] == 'debt' &&
                  e['contactId'] != null &&
                  !byId.containsKey(e['contactId'])))
            [
              e['businessDate'],
              byId[e['contactId']]?.name ?? e['counterpartyName'],
              _kind(
                  e['entryKind'] as String?, byId[e['contactId']]?.trader == true),
              money((e['amount'] as num).toInt(), e['currency'] as String),
              e['currency'],
              e['note'],
            ],
      ]),
    ];
  }

  static String _kind(String? kind, bool trader) => switch (kind) {
        'debt' => trader ? 'شراء بالدين' : 'أخذ بالدين',
        'repayment' => trader ? 'دفعة له' : 'سدّد',
        'expense' => 'مصروف',
        _ => 'دخل',
      };
}
