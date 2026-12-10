import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

/// The period a report covers. All of them sit inside what the phone keeps (the last 90 days).
enum ReportPeriod { today, week, month, quarter }

/// The figures of one currency over the period, in minor units.
class ReportFigures {
  ReportFigures(this.currency, this.exponent);

  final String currency;
  final int exponent;
  var newDebts = 0; // customers took on credit
  var repayments = 0; // customers paid back
  var purchases = 0; // bought from traders on credit
  var traderPayments = 0; // paid to traders
  var income = 0; // cash income
  var expenses = 0; // cash out

  /// Per day (`YYYY-MM-DD`) of the last six days: (debts, repayments) of the customers.
  final days = <String, (int, int)>{};
}

class ReportsState {
  const ReportsState(
      {this.period = ReportPeriod.week, this.figures, this.count = 0});

  final ReportPeriod period;

  /// One per currency, the busiest first; `null` until the first read.
  final List<ReportFigures>? figures;

  /// How many entries the period has.
  final int count;
}

/// What happened in a period, worked out from the entries on the phone.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({
    required this.watchEntriesUseCase,
    required this.watchCustomersUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const ReportsState()) {
    _traders = watchCustomersUseCase(kind: 'trader').listen((t) {
      _traderIds = {for (final CustomerItem x in t) x.id};
      _publish();
    });
    setPeriod(ReportPeriod.week);
  }

  final WatchEntriesUseCase watchEntriesUseCase;
  final WatchCustomersUseCase watchCustomersUseCase;
  final DateTime Function() _clock;
  StreamSubscription<dynamic>? _entries;
  StreamSubscription<dynamic>? _traders;
  var _traderIds = <String>{};
  List<EntryItem>? _rows;

  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// The first day of [p] (inclusive).
  String fromOf(ReportPeriod p) {
    final now = _clock();
    return iso(switch (p) {
      ReportPeriod.today => now,
      ReportPeriod.week => now.subtract(const Duration(days: 6)),
      ReportPeriod.month => DateTime(now.year, now.month),
      ReportPeriod.quarter => now.subtract(const Duration(days: 89)),
    });
  }

  void setPeriod(ReportPeriod p) {
    _entries?.cancel();
    _rows = null;
    emit(ReportsState(period: p));
    _entries = watchEntriesUseCase(EntryQuery(from: fromOf(p), limit: 100000))
        .listen((rows) {
      _rows = rows;
      _publish();
    });
  }

  void _publish() {
    final rows = _rows;
    if (rows == null || isClosed) return;
    final now = _clock();
    final lastSix = [
      for (var i = 5; i >= 0; i--) iso(now.subtract(Duration(days: i)))
    ];
    final by = <String, ReportFigures>{};
    for (final e in rows) {
      final f = by.putIfAbsent(e.currency, () {
        final x = ReportFigures(e.currency, e.exponent);
        for (final d in lastSix) {
          x.days[d] = (0, 0);
        }
        return x;
      });
      final trader = _traderIds.contains(e.contactId);
      switch (e.entryKind) {
        case 'debt':
          if (trader) {
            f.purchases += e.amount;
          } else {
            f.newDebts += e.amount;
          }
        case 'repayment':
          if (trader) {
            f.traderPayments += e.amount;
          } else {
            f.repayments += e.amount;
          }
        case 'expense':
          f.expenses += e.amount;
        default:
          f.income += e.amount;
      }
      final day = f.days[e.businessDate];
      if (day != null && !trader) {
        if (e.entryKind == 'debt') {
          f.days[e.businessDate] = (day.$1 + e.amount, day.$2);
        }
        if (e.entryKind == 'repayment') {
          f.days[e.businessDate] = (day.$1, day.$2 + e.amount);
        }
      }
    }
    final list = by.values.toList()
      ..sort((a, b) => (b.newDebts + b.repayments + b.income + b.expenses)
          .compareTo(a.newDebts + a.repayments + a.income + a.expenses));
    emit(ReportsState(period: state.period, figures: list, count: rows.length));
  }

  @override
  Future<void> close() {
    _entries?.cancel();
    _traders?.cancel();
    return super.close();
  }
}
