import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

class EntriesListState {
  const EntriesListState({
    this.entries,
    this.query = const EntryQuery(),
    this.windowDays = 90,
    this.online = false,
    this.loading = false,
    this.failureCode,
    this.total = 0,
  });

  /// `null` until the first read.
  final List<EntryItem>? entries;
  final EntryQuery query;

  /// How far back the phone keeps entries: a range beyond it is not on the phone.
  final int windowDays;

  /// The list comes from the server (the range starts before the window): shown, not kept on the phone.
  final bool online;
  final bool loading;

  /// Why the online read failed (`NETWORK_ERROR`...): the screen says it needs internet, never a partial list.
  final String? failureCode;

  /// Online: how many entries match in all.
  final int total;

  /// The list may have more than it shows.
  bool get mayHaveMore => online
      ? (entries?.length ?? 0) < total && failureCode == null
      : entries != null && entries!.length >= query.limit;
}

/// The ledger list: what the vendor searches and the range of days. A range inside the phone's window is read from
/// the phone and kept current; a range that starts before it is read from the server (needs internet).
class EntriesListCubit extends Cubit<EntriesListState> {
  final WatchEntriesUseCase watchEntriesUseCase;
  final GetLocalWindowDaysUseCase getLocalWindowDaysUseCase;
  final FetchOnlineEntriesUseCase fetchOnlineEntriesUseCase;
  final DateTime Function() _clock;

  EntriesListCubit({
    required this.watchEntriesUseCase,
    required this.getLocalWindowDaysUseCase,
    required this.fetchOnlineEntriesUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const EntriesListState()) {
    getLocalWindowDaysUseCase().then((days) {
      _windowDays = days;
      if (!isClosed) emit(_copy(windowDays: days));
    });
    _read(state.query);
  }

  var _windowDays = 90;
  StreamSubscription<List<EntryItem>>? _subscription;
  var _onlinePage = 1;

  /// How many more entries each scroll to the end brings (from the phone).
  static const pageSize = 50;

  EntriesListState _copy({
    List<EntryItem>? entries,
    EntryQuery? query,
    int? windowDays,
    bool? online,
    bool? loading,
    String? failureCode,
    bool clearFailure = false,
    int? total,
  }) =>
      EntriesListState(
        entries: entries ?? state.entries,
        query: query ?? state.query,
        windowDays: windowDays ?? state.windowDays,
        online: online ?? state.online,
        loading: loading ?? state.loading,
        failureCode: clearFailure ? null : (failureCode ?? state.failureCode),
        total: total ?? state.total,
      );

  /// The one decision: phone or server.
  bool _needsServer(EntryQuery query) {
    final from = query.from;
    if (from == null) return false;
    return !LocalWindow(days: _windowDays, today: _clock()).isWithin(from);
  }

  void _read(EntryQuery query) {
    _subscription?.cancel();
    if (_needsServer(query)) {
      _onlinePage = 1;
      emit(EntriesListState(
          query: query, windowDays: _windowDays, online: true, loading: true));
      _fetchOnline(query, replace: true);
    } else {
      _subscription = watchEntriesUseCase(query).listen((entries) => emit(
          EntriesListState(
              entries: entries, query: query, windowDays: _windowDays)));
    }
  }

  Future<void> _fetchOnline(EntryQuery query, {required bool replace}) async {
    final result = await fetchOnlineEntriesUseCase(query, page: _onlinePage);
    // the vendor changed the search or range meanwhile: this answer is for an older question
    if (isClosed || state.query != query) return;
    result.fold(
      (failure) => emit(_copy(
        entries: replace ? const [] : state.entries,
        loading: false,
        failureCode: failure.code,
      )),
      (page) => emit(_copy(
        entries: replace ? page.items : [...?state.entries, ...page.items],
        loading: false,
        clearFailure: true,
        total: page.total,
      )),
    );
  }

  void setSearch(String text) =>
      _read(state.query.copyWith(search: text, limit: pageSize));

  /// Only the entries a photographed page made.
  void filterCapture(String captureId) =>
      _read(state.query.copyWith(captureId: captureId, limit: pageSize));

  /// Only this kind of entry (`payment`, `expense`, `debt`, `repayment`); `null` = all.
  void setKind(String? kind) => _read(kind == null
      ? state.query.copyWith(clearKinds: true, limit: pageSize)
      : state.query.copyWith(kinds: {kind}, limit: pageSize));

  /// A range of days (`YYYY-MM-DD`); both `null` clears it.
  void setRange(String? from, String? to) => _read(from == null && to == null
      ? state.query.copyWith(clearRange: true, limit: pageSize)
      : state.query.copyWith(from: from, to: to, limit: pageSize));

  void loadMore() {
    if (!state.mayHaveMore || state.loading) return;
    if (state.online) {
      _onlinePage++;
      emit(_copy(loading: true));
      _fetchOnline(state.query, replace: false);
    } else {
      _read(state.query.copyWith(limit: state.query.limit + pageSize));
    }
  }

  /// Tries the server again after a failed online read.
  void retryOnline() {
    if (state.online) _read(state.query);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
