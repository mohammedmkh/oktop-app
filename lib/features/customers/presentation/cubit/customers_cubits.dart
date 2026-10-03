import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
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
  const CustomerState({this.customer, this.entries, this.loaded = false});

  final CustomerItem? customer;

  /// The customer's entries that are on the phone (the last days); older ones are read online (later task).
  final List<EntryItem>? entries;
  final bool loaded;
}

/// One customer: the balance, and the entries on the phone.
class CustomerCubit extends Cubit<CustomerState> {
  final WatchCustomerUseCase watchCustomerUseCase;
  final WatchEntriesUseCase watchEntriesUseCase;

  CustomerCubit(
      {required this.watchCustomerUseCase, required this.watchEntriesUseCase})
      : super(const CustomerState());

  final _subscriptions = <StreamSubscription<dynamic>>[];

  void load(String id) {
    _subscriptions
      ..add(watchCustomerUseCase(id).listen((c) => emit(
          CustomerState(customer: c, entries: state.entries, loaded: true))))
      ..add(watchEntriesUseCase(EntryQuery(contactId: id, limit: 200)).listen(
          (e) => emit(CustomerState(
              customer: state.customer, entries: e, loaded: state.loaded))));
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
