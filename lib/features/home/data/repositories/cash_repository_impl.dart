import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/currencies/domain/repositories/currencies_repository.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/repositories/cash_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class CashRepositoryImpl extends CashRepository {
  CashRepositoryImpl({
    required this.db,
    required this.state,
    required this.currencies,
  });

  final AppDatabase db;
  final SyncStateStore state;
  final CurrenciesRepository currencies;

  @override
  Stream<List<CashFigure>> watchCash() => db
      .customSelect('select 1',
          readsFrom: {db.syncState, db.outbox, db.contacts})
      .watch()
      .asyncMap((_) => _figures());

  Future<List<CashFigure>> _figures() async {
    final server = await state.readJson(SyncStateStore.cashKey);
    final byCurrency = <String, _Sums>{};
    final exponents = <String, int>{};
    if (server is List) {
      for (final r in server.cast<Map<String, dynamic>>()) {
        final code = r['currency'] as String;
        exponents[code] = (r['exponent'] as num).toInt();
        byCurrency[code] = _Sums(
          opening: (r['opening'] as num).toInt(),
          income:
              (r['income'] as num).toInt() + (r['repayments'] as num).toInt(),
          // what the vendor paid his traders is cash out (Z209); an older server sends no such figure
          expense: (r['expenses'] as num).toInt() +
              ((r['traderPayments'] as num?)?.toInt() ?? 0),
        );
      }
    }
    // what the phone recorded and has not sent yet is not in the server's figures
    final pending = await (db.select(db.outbox)
          ..where(
              (t) => t.kind.equals('transaction') & t.state.equals('pending')))
        .get();
    final traders = {
      for (final c in await (db.select(db.contacts)
            ..where((t) => t.kind.equals('trader')))
          .get())
        c.id
    };
    for (final row in pending) {
      final p = row.payload;
      final code = p['currency'] as String?;
      final amount = (p['amount'] as num?)?.toInt();
      if (code == null || amount == null) continue;
      final kind = p['entryKind'] as String? ?? 'payment';
      final status = p['status'] as String? ?? 'confirmed';
      final sums = byCurrency.putIfAbsent(code, _Sums.new);
      if (kind == 'expense' ||
          (kind == 'repayment' && traders.contains(p['contactId']))) {
        sums.expense += amount;
      } else if (kind == 'repayment') {
        sums.income += amount;
      } else if (kind == 'payment' &&
          (status == 'confirmed' || status == 'unverified')) {
        sums.income += amount;
      }
    }

    final mine = await currencies.read();
    final order = [
      ...mine.chosen,
      for (final c in byCurrency.keys)
        if (!mine.chosen.contains(c)) c,
    ];
    return [
      for (final code in order)
        if (mine.chosen.contains(code) ||
            (byCurrency[code]?.hasMovement ?? false))
          CashFigure(
            currency: code,
            exponent: exponents[code] ?? mine.exponentOf(code),
            balance: (byCurrency[code]?.opening ?? 0) +
                (byCurrency[code]?.income ?? 0) -
                (byCurrency[code]?.expense ?? 0),
            income: byCurrency[code]?.income ?? 0,
            expense: byCurrency[code]?.expense ?? 0,
          ),
    ];
  }
}

class _Sums {
  _Sums({this.opening = 0, this.income = 0, this.expense = 0});

  final int opening;
  int income;
  int expense;

  bool get hasMovement => opening != 0 || income != 0 || expense != 0;
}
