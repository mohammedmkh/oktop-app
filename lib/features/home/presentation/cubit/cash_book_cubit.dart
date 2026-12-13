import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/usecases/watch_cash_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';

class CashBookState {
  const CashBookState(
      {this.figures,
      this.selected,
      this.recent,
      this.captureEnabled = false,
      this.traderIds = const {}});

  /// The traders: a repayment on one of them is money paid out, not received (Z209).
  final Set<String> traderIds;

  /// `null` until the first read. One figure per currency of the business (the default first).
  final List<CashFigure>? figures;

  /// The currency the card shows; the default one until the vendor picks another.
  final String? selected;

  /// The latest cash entries (income, expense, repayments), newest first.
  final List<EntryItem>? recent;

  /// Is photo reading on? When the operator switches it off, every screen about reading is hidden.
  final bool captureEnabled;

  bool get loaded => figures != null && recent != null;

  CashFigure? get current {
    final f = figures;
    if (f == null || f.isEmpty) return null;
    for (final x in f) {
      if (x.currency == selected) return x;
    }
    return f.first;
  }

  /// The recent entries of the shown currency only: amounts of two currencies are never mixed in one list.
  List<EntryItem> get recentOfCurrent {
    final code = current?.currency;
    return [
      for (final e in recent ?? const <EntryItem>[])
        if (code == null || e.currency == code) e
    ];
  }

  CashBookState copyWith(
          {List<CashFigure>? figures,
          String? selected,
          List<EntryItem>? recent,
          bool? captureEnabled,
          Set<String>? traderIds}) =>
      CashBookState(
        traderIds: traderIds ?? this.traderIds,
        figures: figures ?? this.figures,
        selected: selected ?? this.selected,
        recent: recent ?? this.recent,
        captureEnabled: captureEnabled ?? this.captureEnabled,
      );
}

/// The home: the cash per currency and the latest cash entries, both read from the phone.
class CashBookCubit extends Cubit<CashBookState> {
  CashBookCubit({
    required this.watchCashUseCase,
    required this.watchEntriesUseCase,
    required this.watchCaptureEnabledUseCase,
    required this.watchCustomersUseCase,
  }) : super(const CashBookState());

  final WatchCustomersUseCase watchCustomersUseCase;

  final WatchCashUseCase watchCashUseCase;
  final WatchEntriesUseCase watchEntriesUseCase;
  final WatchCaptureEnabledUseCase watchCaptureEnabledUseCase;
  final _subscriptions = <StreamSubscription<dynamic>>[];

  void load() {
    _subscriptions
      ..add(watchCashUseCase().listen((f) => emit(state.copyWith(figures: f))))
      ..add(watchCaptureEnabledUseCase()
          .listen((on) => emit(state.copyWith(captureEnabled: on))))
      ..add(watchEntriesUseCase(const EntryQuery(
              kinds: {'payment', 'expense', 'repayment'}, limit: 200))
          .listen((e) => emit(state.copyWith(recent: e))))
      ..add(watchCustomersUseCase(kind: 'trader').listen(
          (t) => emit(state.copyWith(traderIds: {for (final x in t) x.id}))));
  }

  void select(String currency) => emit(state.copyWith(selected: currency));

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
