import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

class EntriesListState {
  const EntriesListState(
      {this.entries, this.query = const EntryQuery(), this.windowDays = 90});

  /// `null` until the first read.
  final List<EntryItem>? entries;
  final EntryQuery query;

  /// How far back the phone keeps entries: a range beyond it is not on the phone.
  final int windowDays;

  /// The list may have more than it shows: the last read filled the limit.
  bool get mayHaveMore => entries != null && entries!.length >= query.limit;
}

/// The ledger list: what the vendor searches and the range of days, read from the phone and kept current.
class EntriesListCubit extends Cubit<EntriesListState> {
  final WatchEntriesUseCase watchEntriesUseCase;
  final GetLocalWindowDaysUseCase getLocalWindowDaysUseCase;

  EntriesListCubit(
      {required this.watchEntriesUseCase,
      required this.getLocalWindowDaysUseCase})
      : super(const EntriesListState()) {
    getLocalWindowDaysUseCase().then((days) {
      _windowDays = days;
      emit(EntriesListState(
          entries: state.entries, query: state.query, windowDays: days));
    });
    _watch(state.query);
  }

  var _windowDays = 90;

  StreamSubscription<List<EntryItem>>? _subscription;

  /// How many more entries each scroll to the end brings.
  static const pageSize = 50;

  void _watch(EntryQuery query) {
    _subscription?.cancel();
    _subscription = watchEntriesUseCase(query).listen((entries) => emit(
        EntriesListState(
            entries: entries, query: query, windowDays: _windowDays)));
  }

  void setSearch(String text) =>
      _watch(state.query.copyWith(search: text, limit: pageSize));

  /// A range of days (`YYYY-MM-DD`); both `null` clears it.
  void setRange(String? from, String? to) => _watch(from == null && to == null
      ? state.query.copyWith(clearRange: true, limit: pageSize)
      : state.query.copyWith(from: from, to: to, limit: pageSize));

  void loadMore() {
    if (!state.mayHaveMore) return;
    _watch(state.query.copyWith(limit: state.query.limit + pageSize));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
