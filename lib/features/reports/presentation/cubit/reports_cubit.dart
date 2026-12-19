import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/usecases/watch_cash_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';

/// The period a report covers. All of them sit inside what the phone keeps (the last 90 days).
enum ReportPeriod { today, week, month, custom }

/// What the one chart shows.
enum ChartKind { customers, traders, cash }

/// The figures of one currency over a period, in minor units.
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

  /// Share of the new debts that came back as repayments (0-100); `null` when there were no new debts.
  int? get collectionRate =>
      newDebts <= 0 ? null : (repayments * 100 / newDebts).round();
}

/// One day of the chart: two bars for each of the three views.
class ChartDay {
  ChartDay(this.day);

  final String day;
  var custDebt = 0;
  var custRepay = 0;
  var traderBuy = 0;
  var traderPay = 0;
  var income = 0;
  var expense = 0;

  (int, int) of(ChartKind k) => switch (k) {
        ChartKind.customers => (custDebt, custRepay),
        ChartKind.traders => (traderBuy, traderPay),
        ChartKind.cash => (income, expense),
      };
}

/// One customer among the busiest of the period.
class ActiveCustomer {
  ActiveCustomer(this.name);

  final String name;
  var moves = 0;
  var took = 0;
  var paid = 0;
}

/// «Where you stand now» for one currency: not tied to any period.
class Overview {
  Overview(this.currency, this.exponent);

  final String currency;
  final int exponent;
  var customersOwe = 0; // what the customers owe the business
  var owedToTraders = 0; // what the business owes its traders
  var owingCount = 0; // customers who owe in this currency
  var lateCount = 0;
  var owedByCount = 0;
  var traderCount = 0;
  int? cash; // the cash box now
  final top = <CustomerItem>[];
}

class ReportsState {
  const ReportsState({
    this.period = ReportPeriod.month,
    this.from = '',
    this.to = '',
    this.currency,
    this.currencies = const [],
    this.figures,
    this.previous,
    this.overview,
    this.chart = const [],
    this.chartKind = ChartKind.customers,
    this.active = const [],
    this.customerCount = 0,
    this.traderCount = 0,
    this.count = 0,
    this.writtenOff = 0,
    this.forgiven = 0,
    this.personal = false,
  });

  /// A personal notebook (Z240): the words say «people», not customers and traders.
  final bool personal;

  /// What deleting accounts in the period lost (they owed) and kept (the business owed them), in [currency].
  final int writtenOff;
  final int forgiven;

  final ReportPeriod period;

  /// The period's first and last day, `YYYY-MM-DD`.
  final String from;
  final String to;

  /// The currency every figure is shown in, and all the currencies the business has.
  final String? currency;
  final List<String> currencies;

  /// `null` until the first read. [previous] is the period before, `null` when it is out of the phone's window.
  final ReportFigures? figures;
  final ReportFigures? previous;
  final Overview? overview;
  final List<ChartDay> chart;
  final ChartKind chartKind;
  final List<ActiveCustomer> active;
  final int customerCount;
  final int traderCount;

  /// How many entries the period has.
  final int count;

  bool get loaded => overview != null && figures != null;
}

/// What stands now and what happened in a period, worked out from the entries and the people on the phone.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit({
    required this.watchEntriesUseCase,
    required this.watchCustomersUseCase,
    required this.watchCashUseCase,
    WatchDeletedUseCase? watchDeletedUseCase,
    WatchPersonalUseCase? watchPersonalUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const ReportsState()) {
    _people = watchCustomersUseCase().listen((p) {
      _peopleList = p;
      _publish();
    });
    _cash = watchCashUseCase().listen((c) {
      _cashList = c;
      _publish();
    });
    _deleted = watchDeletedUseCase?.call().listen((d) {
      _deletedList = d;
      _publish();
    });
    _personalSub = watchPersonalUseCase?.call().listen((on) {
      _personal = on;
      _publish();
    });
    setPeriod(ReportPeriod.month);
  }

  StreamSubscription<bool>? _personalSub;
  var _personal = false;

  StreamSubscription<List<DeletedPerson>>? _deleted;
  List<DeletedPerson> _deletedList = const [];

  final WatchEntriesUseCase watchEntriesUseCase;
  final WatchCustomersUseCase watchCustomersUseCase;
  final WatchCashUseCase watchCashUseCase;
  final DateTime Function() _clock;
  StreamSubscription<dynamic>? _entries;
  StreamSubscription<dynamic>? _people;
  StreamSubscription<dynamic>? _cash;
  List<CustomerItem> _peopleList = const [];
  List<CashFigure> _cashList = const [];
  List<EntryItem>? _rows;
  String? _currency;
  var _kind = ChartKind.customers;
  var _period = ReportPeriod.month;
  late String _from;
  late String _to;
  String? _prevFrom;
  String? _prevTo;

  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// How far back the phone keeps ordinary entries.
  static const windowDays = 90;

  void setCurrency(String c) {
    _currency = c;
    _publish();
  }

  void setChartKind(ChartKind k) {
    _kind = k;
    _publish();
  }

  /// A period; [from] and [to] only for [ReportPeriod.custom].
  void setPeriod(ReportPeriod p, {DateTime? from, DateTime? to}) {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    DateTime f;
    DateTime t = today;
    DateTime pf;
    DateTime pt;
    switch (p) {
      case ReportPeriod.today:
        f = today;
        pf = pt = today.subtract(const Duration(days: 1));
      case ReportPeriod.week:
        f = today.subtract(const Duration(days: 6));
        pf = today.subtract(const Duration(days: 13));
        pt = today.subtract(const Duration(days: 7));
      case ReportPeriod.month:
        f = DateTime(today.year, today.month);
        pf = DateTime(today.year, today.month - 1);
        final lastOfPrev = DateTime(today.year, today.month, 0).day;
        pt = DateTime(
            pf.year, pf.month, today.day < lastOfPrev ? today.day : lastOfPrev);
      case ReportPeriod.custom:
        f = from ?? today.subtract(const Duration(days: 29));
        t = to ?? today;
        final days = t.difference(f).inDays + 1;
        pt = f.subtract(const Duration(days: 1));
        pf = f.subtract(Duration(days: days));
    }
    _period = p;
    _from = iso(f);
    _to = iso(t);
    final limit = iso(today.subtract(const Duration(days: windowDays - 1)));
    final inWindow = iso(pf).compareTo(limit) >= 0;
    _prevFrom = inWindow ? iso(pf) : null;
    _prevTo = inWindow ? iso(pt) : null;
    _entries?.cancel();
    _rows = null;
    // one read covers the period, the one before it and the last seven days of the chart
    final sixAgo = iso(today.subtract(const Duration(days: 6)));
    var start = _prevFrom ?? _from;
    if (sixAgo.compareTo(start) < 0) start = sixAgo;
    _entries = watchEntriesUseCase(
            EntryQuery(from: start, limit: 100000, includeRemoved: true))
        .listen((rows) {
      _rows = rows;
      _publish();
    });
  }

  static bool _in(String day, String from, String to) =>
      day.compareTo(from) >= 0 && day.compareTo(to) <= 0;

  void _add(ReportFigures f, EntryItem e, bool trader) {
    switch (e.entryKind) {
      case 'debt':
        trader ? f.purchases += e.amount : f.newDebts += e.amount;
      case 'repayment':
        trader ? f.traderPayments += e.amount : f.repayments += e.amount;
      case 'expense':
        f.expenses += e.amount;
      default:
        f.income += e.amount;
    }
  }

  void _publish() {
    final rows = _rows;
    if (rows == null || isClosed) return;
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final traderIds = {
      for (final p in _peopleList)
        if (p.isTrader) p.id
    };
    final customers = [
      for (final p in _peopleList)
        if (!p.isTrader) p
    ];
    final names = {for (final p in _peopleList) p.id: p.name};

    // every currency the business has, the default (first balance) currency leading
    final exponents = <String, int>{};
    final order = <String>[];
    void see(String c, int x) {
      if (exponents.putIfAbsent(c, () => x) == x && !order.contains(c))
        order.add(c);
    }

    for (final c in _cashList) {
      see(c.currency, c.exponent);
    }
    for (final p in _peopleList) {
      for (final b in p.balances) {
        see(b.currency, b.exponent);
      }
    }
    for (final e in rows) {
      see(e.currency, e.exponent);
    }
    final cur = (_currency != null && order.contains(_currency))
        ? _currency!
        : (order.isEmpty ? null : order.first);
    if (cur == null) {
      emit(ReportsState(
          personal: _personal,
          period: _period,
          from: _from,
          to: _to,
          figures: ReportFigures('', 2),
          overview: Overview('', 2),
          chartKind: _kind));
      return;
    }
    final exp = exponents[cur] ?? 2;

    final figures = ReportFigures(cur, exp);
    final previous = _prevFrom == null ? null : ReportFigures(cur, exp);
    final lastSeven = [
      for (var i = 6; i >= 0; i--) iso(today.subtract(Duration(days: i)))
    ];
    final days = {for (final d in lastSeven) d: ChartDay(d)};
    final activeBy = <String, ActiveCustomer>{};
    var count = 0;
    for (final e in rows) {
      if (e.currency != cur || e.refused) continue;
      final trader = traderIds.contains(e.contactId);
      final d = e.businessDate;
      if (_in(d, _from, _to)) {
        _add(figures, e, trader);
        count++;
        if (!trader &&
            e.contactId != null &&
            !e.contactRemoved &&
            (e.entryKind == 'debt' || e.entryKind == 'repayment')) {
          final a = activeBy.putIfAbsent(
              e.contactId!, () => ActiveCustomer(names[e.contactId] ?? e.name));
          a.moves++;
          e.entryKind == 'debt' ? a.took += e.amount : a.paid += e.amount;
        }
      }
      if (previous != null && _in(d, _prevFrom!, _prevTo!))
        _add(previous, e, trader);
      final day = days[d];
      if (day != null) {
        switch (e.entryKind) {
          case 'debt':
            trader ? day.traderBuy += e.amount : day.custDebt += e.amount;
          case 'repayment':
            trader ? day.traderPay += e.amount : day.custRepay += e.amount;
          case 'expense':
            day.expense += e.amount;
          default:
            day.income += e.amount;
        }
      }
    }

    final overview = Overview(cur, exp);
    final owing = <CustomerItem>[];
    for (final c in customers) {
      final b = c.owed.where((x) => x.currency == cur);
      if (b.isEmpty) continue;
      overview.customersOwe += b.first.amount;
      overview.owingCount++;
      owing.add(c);
      if (CustomersListState.isLate(c, now)) overview.lateCount++;
    }
    overview.owedByCount = owing.length;
    overview.traderCount = traderIds.length;
    for (final p in _peopleList.where((p) => p.isTrader)) {
      for (final b in p.owed.where((x) => x.currency == cur)) {
        overview.owedToTraders += b.amount;
      }
    }
    for (final c in _cashList) {
      if (c.currency == cur) overview.cash = c.balance;
    }
    int owedIn(CustomerItem c) =>
        c.owed.firstWhere((x) => x.currency == cur).amount;
    owing.sort((a, b) => owedIn(b).compareTo(owedIn(a)));
    overview.top.addAll(owing.take(3));

    final active = activeBy.values.toList()
      ..sort((a, b) => b.moves.compareTo(a.moves));
    var writtenOff = 0;
    var forgiven = 0;
    for (final p in _deletedList) {
      if (!_in(iso(p.deletedAt), _from, _to)) continue;
      for (final x in p.closed.where((x) => x.currency == cur)) {
        x.amount > 0 ? writtenOff += x.amount : forgiven -= x.amount;
      }
    }
    emit(ReportsState(
      personal: _personal,
      writtenOff: writtenOff,
      forgiven: forgiven,
      period: _period,
      from: _from,
      to: _to,
      currency: cur,
      currencies: order,
      figures: figures,
      previous: previous,
      overview: overview,
      chart: days.values.toList(),
      chartKind: _kind,
      active: active.take(3).toList(),
      customerCount: customers.length,
      traderCount: traderIds.length,
      count: count,
    ));
  }

  @override
  Future<void> close() {
    _entries?.cancel();
    _people?.cancel();
    _cash?.cancel();
    _deleted?.cancel();
    _personalSub?.cancel();
    return super.close();
  }
}
