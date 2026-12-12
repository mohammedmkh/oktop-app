import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';

/// One line of a statement: a debt (`debt` > 0) or a repayment (`paid` > 0), and the balance right after it.
class StatementRow {
  const StatementRow(
      {required this.date,
      required this.debt,
      required this.paid,
      required this.balance,
      this.note = ''});

  final String date;
  final int debt;
  final int paid;
  final int balance;
  final String note;
}

/// One currency of a statement: what was owed before [rows], the rows oldest first, and what is owed after them.
class CurrencyStatement {
  const CurrencyStatement(
      {required this.currency,
      required this.exponent,
      required this.opening,
      required this.rows});

  final String currency;
  final int exponent;
  final int opening;
  final List<StatementRow> rows;

  int get debts => rows.fold<int>(0, (sum, r) => sum + r.debt);
  int get paid => rows.fold<int>(0, (sum, r) => sum + r.paid);
  int get closing => opening + debts - paid;
}

/// The statement of [from]..[to] (`YYYY-MM-DD`, [from] null = everything). [entries] must hold every entry of the person
/// from [from] until now, not only until [to]: what he owed before [from] is today's balance walked back over them.
List<CurrencyStatement> buildStatement(
    {required List<CurrencyAmount> balances,
    required List<EntryItem> entries,
    required String? from,
    required String to}) {
  int delta(EntryItem e) => e.entryKind == 'debt'
      ? e.amount
      : e.entryKind == 'repayment'
          ? -e.amount
          : 0;
  final all = [
    for (final e in entries)
      if (delta(e) != 0 &&
          (from == null || e.businessDate.compareTo(from) >= 0))
        e
  ]..sort((a, b) {
      final day = a.businessDate.compareTo(b.businessDate);
      return day != 0 ? day : a.recordedAt.compareTo(b.recordedAt);
    });
  final exponents = {
    for (final e in all) e.currency: e.exponent,
    for (final b in balances) b.currency: b.exponent,
  };
  final out = <CurrencyStatement>[];
  for (final currency in exponents.keys) {
    final mine = all.where((e) => e.currency == currency).toList();
    final now = balances
        .where((b) => b.currency == currency)
        .fold<int>(0, (sum, b) => sum + b.amount);
    final opening = now - mine.fold<int>(0, (sum, e) => sum + delta(e));
    var balance = opening;
    final rows = <StatementRow>[];
    for (final e in mine) {
      if (e.businessDate.compareTo(to) > 0) break;
      final d = delta(e);
      balance += d;
      rows.add(StatementRow(
          date: e.businessDate,
          debt: d > 0 ? d : 0,
          paid: d < 0 ? -d : 0,
          balance: balance,
          note: e.note));
    }
    if (rows.isNotEmpty || opening != 0) {
      out.add(CurrencyStatement(
          currency: currency,
          exponent: exponents[currency]!,
          opening: opening,
          rows: rows));
    }
  }
  return out;
}
