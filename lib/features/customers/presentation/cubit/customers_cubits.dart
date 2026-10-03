import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

class CustomersListState {
  const CustomersListState(
      {this.customers, this.search = '', this.onlyOwing = false});

  /// `null` until the first read.
  final List<CustomerItem>? customers;
  final String search;
  final bool onlyOwing;
}

/// The customers with their balances; a search and the "owes" filter.
class CustomersListCubit extends Cubit<CustomersListState> {
  final WatchCustomersUseCase watchCustomersUseCase;

  CustomersListCubit({required this.watchCustomersUseCase})
      : super(const CustomersListState()) {
    _watch('', false);
  }

  StreamSubscription<List<CustomerItem>>? _subscription;

  void _watch(String search, bool onlyOwing) {
    _subscription?.cancel();
    _subscription = watchCustomersUseCase(search: search, onlyOwing: onlyOwing)
        .listen((c) => emit(CustomersListState(
            customers: c, search: search, onlyOwing: onlyOwing)));
  }

  void setSearch(String text) => _watch(text, state.onlyOwing);

  void setOnlyOwing(bool value) => _watch(state.search, value);

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

class CustomerState {
  const CustomerState({
    this.customer,
    this.entries,
    this.loaded = false,
    this.older,
    this.olderLoading = false,
    this.olderFailureCode,
    this.olderTotal = 0,
  });

  final CustomerItem? customer;

  /// The customer's entries that are on the phone (the last days).
  final List<EntryItem>? entries;
  final bool loaded;

  /// Older entries read from the server on request: shown, never stored. `null` = not asked for yet.
  final List<EntryItem>? older;
  final bool olderLoading;
  final String? olderFailureCode;
  final int olderTotal;

  bool get olderHasMore => older != null && older!.length < olderTotal;

  CustomerState copyWith({
    CustomerItem? customer,
    bool clearCustomer = false,
    List<EntryItem>? entries,
    bool? loaded,
    List<EntryItem>? older,
    bool? olderLoading,
    String? olderFailureCode,
    bool clearOlderFailure = false,
    int? olderTotal,
  }) =>
      CustomerState(
        customer: clearCustomer ? null : (customer ?? this.customer),
        entries: entries ?? this.entries,
        loaded: loaded ?? this.loaded,
        older: older ?? this.older,
        olderLoading: olderLoading ?? this.olderLoading,
        olderFailureCode: clearOlderFailure
            ? null
            : (olderFailureCode ?? this.olderFailureCode),
        olderTotal: olderTotal ?? this.olderTotal,
      );
}

/// One customer: the balance, the entries on the phone, and (on request, with internet) the older ones.
class CustomerCubit extends Cubit<CustomerState> {
  final WatchCustomerUseCase watchCustomerUseCase;
  final WatchEntriesUseCase watchEntriesUseCase;
  final FetchOnlineEntriesUseCase fetchOnlineEntriesUseCase;
  final GetLocalWindowDaysUseCase getLocalWindowDaysUseCase;
  final DateTime Function() _clock;

  CustomerCubit({
    required this.watchCustomerUseCase,
    required this.watchEntriesUseCase,
    required this.fetchOnlineEntriesUseCase,
    required this.getLocalWindowDaysUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const CustomerState());

  final _subscriptions = <StreamSubscription<dynamic>>[];
  late String _id;
  var _olderPage = 1;

  void load(String id) {
    _id = id;
    _subscriptions
      ..add(watchCustomerUseCase(id).listen((c) => emit(c == null
          ? state.copyWith(clearCustomer: true, loaded: true)
          : state.copyWith(customer: c, loaded: true))))
      ..add(watchEntriesUseCase(EntryQuery(contactId: id, limit: 200))
          .listen((e) => emit(state.copyWith(entries: e))));
  }

  /// The entries from before the phone's window, from the server (the first page, or the next one).
  Future<void> loadOlder() async {
    if (state.olderLoading) return;
    final next = state.older == null ? 1 : _olderPage + 1;
    emit(state.copyWith(olderLoading: true, clearOlderFailure: true));
    final window =
        LocalWindow(days: await getLocalWindowDaysUseCase(), today: _clock());
    final result = await fetchOnlineEntriesUseCase(
        EntryQuery(contactId: _id, to: window.lastOlderDay),
        page: next);
    if (isClosed) return;
    _olderPage = next;
    result.fold(
      (f) =>
          emit(state.copyWith(olderLoading: false, olderFailureCode: f.code)),
      (page) => emit(state.copyWith(
        older: [...?(next == 1 ? null : state.older), ...page.items],
        olderTotal: page.total,
        olderLoading: false,
      )),
    );
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
