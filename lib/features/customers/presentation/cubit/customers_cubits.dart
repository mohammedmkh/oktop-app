import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';

/// Which people the debts book lists.
enum PeopleFilter { all, owing, weOwe, late, settled }

/// Their order: the biggest balance first (the default), the smallest, by name, the latest movement, or the latest added.
enum PeopleSort { largest, smallest, name, lastMove, newest }

class CustomersListState {
  const CustomersListState({
    this.people,
    this.kind = 'customer',
    this.search = '',
    this.filter = PeopleFilter.all,
    this.sort = PeopleSort.largest,
    this.movedThisMonth = const {},
    this.voiceEnabled = false,
    this.personal = false,
  });

  /// Every customer (or every trader) of the chosen [kind], the latest entry first; `null` until the first read.
  final List<CustomerItem>? people;
  final String kind;
  final String search;
  final PeopleFilter filter;
  final PeopleSort sort;

  /// Repayments received from the customers (or paid to the traders) since the first of the month, per currency.
  final Map<String, int> movedThisMonth;

  /// Writing an entry as a sentence is on for this business (the operator's switch, Z239).
  final bool voiceEnabled;

  /// A personal notebook (Z240): customers and traders are one list of people; `owing` is who owes the vendor, `weOwe` is
  /// who he owes.
  final bool personal;

  /// The filters shown: «we owe» only where the two lists are one.
  List<PeopleFilter> get filters => [
        for (final f in PeopleFilter.values)
          if (f != PeopleFilter.weOwe || personal) f
      ];

  bool get traders => kind == 'trader';

  /// Owes and nothing moved for [lateAfterDays] days.
  static const lateAfterDays = 30;

  static bool isLate(CustomerItem c, DateTime now) {
    if (c.standing != CustomerStanding.owes) return false;
    final last = DateTime.tryParse(c.lastEntryAt ?? '');
    return last == null ||
        now.difference(last.toLocal()).inDays >= lateAfterDays;
  }

  /// What the list shows: the search, then the filter, in the chosen order.
  List<CustomerItem>? get visible {
    final all = people;
    if (all == null) return null;
    final q = search.trim();
    final now = DateTime.now();
    return [
      for (final c in all)
        if (matchesSearch(q, name: c.name, phone: c.phone) &&
            _matches(filter, c, now))
          c
    ]..sort(_order);
  }

  bool _matches(PeopleFilter f, CustomerItem c, DateTime now) => switch (f) {
        PeopleFilter.all => true,
        PeopleFilter.owing =>
          c.standing == CustomerStanding.owes && !(personal && c.isTrader),
        PeopleFilter.weOwe => c.standing == CustomerStanding.owes && c.isTrader,
        PeopleFilter.late => isLate(c, now) && !(personal && c.isTrader),
        PeopleFilter.settled => c.standing != CustomerStanding.owes,
      };

  /// How many of the people matching the search are in [f]: the small number on each filter.
  int countOf(PeopleFilter f) {
    final q = search.trim();
    final now = DateTime.now();
    return (people ?? const <CustomerItem>[])
        .where((c) =>
            matchesSearch(q, name: c.name, phone: c.phone) &&
            _matches(f, c, now))
        .length;
  }

  /// The size of the balance in the business currency (the first one): a credit is below zero.
  static int _size(CustomerItem c) =>
      c.balances.isEmpty ? 0 : c.balances.first.amount;

  int _order(CustomerItem a, CustomerItem b) {
    switch (sort) {
      case PeopleSort.largest:
      case PeopleSort.smallest:
        final d = sort == PeopleSort.largest
            ? _size(b).compareTo(_size(a))
            : _size(a).compareTo(_size(b));
        return d != 0 ? d : a.name.compareTo(b.name);
      case PeopleSort.name:
        return a.name.compareTo(b.name);
      // ids are made in time order, so a later one was added later
      case PeopleSort.newest:
        return b.id.compareTo(a.id);
      case PeopleSort.lastMove:
        break;
    }
    // no movement at all comes last; one not sent yet counts
    final last = (b.lastEntryAt ?? '').compareTo(a.lastEntryAt ?? '');
    return last != 0 ? last : a.name.compareTo(b.name);
  }

  /// What all of them owe (traders: what the vendor owes them), per currency, the default currency first.
  List<CurrencyAmount> get owedTotal =>
      _sumOwed((people ?? const <CustomerItem>[])
          .where((c) => !personal || !c.isTrader));

  /// In a personal notebook: what the vendor owes the people who are traders, per currency.
  List<CurrencyAmount> get iOweTotal => _sumOwed(
      (people ?? const <CustomerItem>[]).where((c) => personal && c.isTrader));

  static List<CurrencyAmount> _sumOwed(Iterable<CustomerItem> list) {
    final sums = <String, CurrencyAmount>{};
    for (final c in list) {
      for (final b in c.owed) {
        final had = sums[b.currency]?.amount ?? 0;
        sums[b.currency] = CurrencyAmount(
            currency: b.currency, exponent: b.exponent, amount: had + b.amount);
      }
    }
    return sums.values.toList();
  }

  /// What the late customers owe in the first currency of [owedTotal] (the one the big figure shows).
  int get lateOwed {
    final cur = owedTotal.isEmpty ? null : owedTotal.first.currency;
    if (cur == null || traders) return 0;
    final now = DateTime.now();
    var sum = 0;
    for (final c in people ?? const <CustomerItem>[]) {
      if (!isLate(c, now)) continue;
      for (final b in c.owed) {
        if (b.currency == cur) sum += b.amount;
      }
    }
    return sum;
  }

  int get lateCount {
    final now = DateTime.now();
    return (people ?? const <CustomerItem>[])
        .where((c) => isLate(c, now))
        .length;
  }

  CustomersListState copyWith({
    List<CustomerItem>? people,
    String? kind,
    String? search,
    PeopleFilter? filter,
    PeopleSort? sort,
    Map<String, int>? movedThisMonth,
    bool? voiceEnabled,
    bool? personal,
  }) =>
      CustomersListState(
        people: people ?? this.people,
        kind: kind ?? this.kind,
        search: search ?? this.search,
        filter: filter ?? this.filter,
        sort: sort ?? this.sort,
        movedThisMonth: movedThisMonth ?? this.movedThisMonth,
        voiceEnabled: voiceEnabled ?? this.voiceEnabled,
        personal: personal ?? this.personal,
      );
}

/// The debts book: the customers or the traders with their balances, a search and a filter, and what moved this month.
class CustomersListCubit extends Cubit<CustomersListState> {
  final WatchCustomersUseCase watchCustomersUseCase;
  final WatchEntriesUseCase watchEntriesUseCase;
  final WatchVoiceEnabledUseCase? watchVoiceEnabledUseCase;
  final WatchPersonalUseCase? watchPersonalUseCase;
  final DateTime Function() _clock;

  CustomersListCubit({
    required this.watchCustomersUseCase,
    required this.watchEntriesUseCase,
    this.watchVoiceEnabledUseCase,
    this.watchPersonalUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const CustomersListState()) {
    _watch('customer');
    _voice = watchVoiceEnabledUseCase
        ?.call()
        .listen((on) => emit(state.copyWith(voiceEnabled: on)));
    // a notebook turned personal (or back) changes the list at the next sync, with nothing deleted
    _personal = watchPersonalUseCase?.call().listen((on) {
      if (on == state.personal) return;
      _watch(on ? 'all' : 'customer', personal: on);
    });
  }

  StreamSubscription<bool>? _voice;
  StreamSubscription<bool>? _personal;

  StreamSubscription<List<CustomerItem>>? _people;
  StreamSubscription<List<EntryItem>>? _month;

  void _watch(String kind, {bool? personal}) {
    _people?.cancel();
    _month?.cancel();
    emit(CustomersListState(
        kind: kind,
        search: state.search,
        filter: state.filter,
        sort: state.sort,
        voiceEnabled: state.voiceEnabled,
        personal: personal ?? state.personal));
    _people = watchCustomersUseCase(kind: kind == 'all' ? null : kind)
        .listen((p) => emit(state.copyWith(people: p)));
    final now = _clock();
    final first =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-01';
    _month = watchEntriesUseCase(
            EntryQuery(from: first, kinds: const {'repayment'}, limit: 5000))
        .listen((entries) {
      final ids = {
        for (final p in state.people ?? const <CustomerItem>[]) p.id
      };
      final sums = <String, int>{};
      for (final e in entries) {
        if (e.contactId == null || !ids.contains(e.contactId)) continue;
        sums[e.currency] = (sums[e.currency] ?? 0) + e.amount;
      }
      emit(state.copyWith(movedThisMonth: sums));
    });
  }

  void setKind(String kind) {
    if (kind != state.kind) _watch(kind);
  }

  void setSearch(String text) => emit(state.copyWith(search: text));

  void setFilter(PeopleFilter f) => emit(state.copyWith(filter: f));

  void setSort(PeopleSort s) => emit(state.copyWith(sort: s));

  @override
  Future<void> close() {
    _people?.cancel();
    _month?.cancel();
    _voice?.cancel();
    _personal?.cancel();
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
    this.hasAll = false,
  });

  final CustomerItem? customer;

  /// [entries] are all there are: nothing older is asked of the server.
  final bool hasAll;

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
    bool? hasAll,
  }) =>
      CustomerState(
        hasAll: hasAll ?? this.hasAll,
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
  final DeleteCustomerUseCase deleteCustomerUseCase;
  final RestoreCustomerUseCase restoreCustomerUseCase;
  final EditCustomerUseCase editCustomerUseCase;
  final FindLookalikesUseCase findLookalikesUseCase;
  final DateTime Function() _clock;

  CustomerCubit({
    required this.watchCustomerUseCase,
    required this.watchEntriesUseCase,
    required this.fetchOnlineEntriesUseCase,
    required this.getLocalWindowDaysUseCase,
    required this.deleteCustomerUseCase,
    required this.restoreCustomerUseCase,
    required this.editCustomerUseCase,
    required this.findLookalikesUseCase,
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
          .listen((e) {
        // a phone that holds everything shows all of this person's entries, from its own database
        if (!_all) emit(state.copyWith(entries: e));
      }));
    getLocalWindowDaysUseCase().then((days) {
      if (isClosed || days < LocalWindow.everything) return;
      _all = true;
      _subscriptions.add(
          watchEntriesUseCase(EntryQuery(contactId: id, limit: 100000))
              .listen((e) => emit(state.copyWith(entries: e, hasAll: true))));
    });
  }

  var _all = false;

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

  /// Soft delete: gone from the phone's lists, kept on the server. `null` = done.
  Future<Failure?> delete() async =>
      (await deleteCustomerUseCase(_id)).fold((f) => f, (_) => null);

  /// A new name or phone (Z230); `null` when saved.
  Future<Failure?> edit({required String name, required String phone}) async =>
      (await editCustomerUseCase(_id, name: name, phone: phone))
          .fold((f) => f, (_) => null);

  /// The others with the same name or number, to warn before saving (never refused).
  Future<({List<String> sameName, List<String> samePhone})> lookalikes(
          {required String name, required String phone}) =>
      findLookalikesUseCase(_id, name: name, phone: phone);

  /// The undo of [delete], right after it (it emits nothing, so it works after the page is gone).
  Future<Failure?> restore() async =>
      (await restoreCustomerUseCase(_id)).fold((f) => f, (_) => null);

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
