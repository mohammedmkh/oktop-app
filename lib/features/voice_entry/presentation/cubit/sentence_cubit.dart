import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/voice_entry/domain/logic/sentence_parser.dart';

/// One line of the confirmation: what was read, with the person the vendor picked when the words fit several.
class SentenceLine {
  const SentenceLine({required this.entry, this.picked});

  final SpokenEntry entry;
  final SpokenPerson? picked;

  SpokenPerson? get person => picked ?? entry.person;
  bool get ready =>
      entry.kind != null &&
      entry.hundredths != null &&
      (entry.kind == SpokenKind.expense ||
          entry.kind == SpokenKind.income ||
          person != null);
}

class SentenceState {
  const SentenceState({
    this.read = false,
    this.lines = const [],
    this.saving = false,
    this.saved = false,
    this.failure,
  });

  /// A sentence was read (even if it held nothing).
  final bool read;
  final List<SentenceLine> lines;
  final bool saving;
  final bool saved;
  final Failure? failure;

  bool get canSave =>
      lines.isNotEmpty && lines.every((l) => l.ready) && !saving;

  SentenceState copyWith(
          {bool? read,
          List<SentenceLine>? lines,
          bool? saving,
          bool? saved,
          Failure? failure,
          bool clearFailure = false}) =>
      SentenceState(
        read: read ?? this.read,
        lines: lines ?? this.lines,
        saving: saving ?? this.saving,
        saved: saved ?? this.saved,
        failure: clearFailure ? null : failure ?? this.failure,
      );
}

/// Reads a sentence into entries on the phone and saves them, after the vendor confirms, the way the entry form does.
class SentenceCubit extends Cubit<SentenceState> {
  SentenceCubit({
    required this.watchCustomersUseCase,
    required this.getEntryFormContextUseCase,
    required this.addEntryUseCase,
  }) : super(const SentenceState());

  final WatchCustomersUseCase watchCustomersUseCase;
  final GetEntryFormContextUseCase getEntryFormContextUseCase;
  final AddEntryUseCase addEntryUseCase;

  var _items = <String, CustomerItem>{};
  var _currency = '';
  var _exponents = <String, int>{};

  /// Customers and traders of the book, and the currencies the business offers.
  Future<void> load() async {
    final customers = await watchCustomersUseCase(kind: 'customer').first;
    final traders = await watchCustomersUseCase(kind: 'trader').first;
    final form = await getEntryFormContextUseCase();
    _items = {
      for (final c in [...customers, ...traders]) c.id: c
    };
    _currency = form.currency;
    _exponents = {for (final c in form.currencies) c.code: c.exponent};
  }

  List<SpokenPerson> get _people => [
        for (final c in _items.values)
          SpokenPerson(id: c.id, name: c.name, isTrader: c.isTrader)
      ];

  void readText(String text) {
    final entries = SentenceParser.parse(text, _people);
    emit(SentenceState(
        read: true, lines: [for (final e in entries) SentenceLine(entry: e)]));
  }

  void pick(int index, SpokenPerson person) {
    final lines = [...state.lines];
    lines[index] = SentenceLine(entry: lines[index].entry, picked: person);
    emit(state.copyWith(lines: lines, clearFailure: true));
  }

  void remove(int index) {
    final lines = [...state.lines]..removeAt(index);
    emit(state.copyWith(lines: lines));
  }

  void again() => emit(const SentenceState());

  String currencyOf(SentenceLine l) =>
      l.entry.currency != null && _exponents.containsKey(l.entry.currency)
          ? l.entry.currency!
          : _currency;

  int exponentOf(String currency) => _exponents[currency] ?? 2;

  /// The amount in the currency's smallest unit (the sentence says hundredths; JOD has three decimals).
  int minorOf(SentenceLine l) {
    final e = exponentOf(currencyOf(l));
    final h = l.entry.hundredths ?? 0;
    return e >= 2 ? h * _pow10(e - 2) : (h / _pow10(2 - e)).round();
  }

  static int _pow10(int n) => n <= 0 ? 1 : 10 * _pow10(n - 1);

  /// The person's balance in the entry's currency now, and after it (a debt or a purchase adds; a payment takes off).
  ({int now, int after, int exponent, String currency})? balances(
      SentenceLine l) {
    final p = l.person;
    if (p == null) return null;
    final item = _items[p.id];
    if (item == null) return null;
    final currency = currencyOf(l);
    final now = item.balances
        .where((b) => b.currency == currency)
        .fold<int>(0, (s, b) => s + b.amount);
    final up = l.entry.kind == SpokenKind.customerDebt ||
        l.entry.kind == SpokenKind.traderPurchase;
    final moved = minorOf(l);
    return (
      now: now,
      after: up ? now + moved : now - moved,
      exponent: exponentOf(currency),
      currency: currency
    );
  }

  Future<void> save() async {
    if (!state.canSave) return;
    emit(state.copyWith(saving: true, clearFailure: true));
    final today = DateTime.now();
    final date =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final left = <SentenceLine>[];
    Failure? failed;
    for (final l in state.lines) {
      if (failed != null) {
        left.add(l);
        continue;
      }
      final kind = l.entry.kind!;
      final result = await addEntryUseCase(NewEntry(
        businessDate: date,
        amount: minorOf(l),
        currency: currencyOf(l),
        name: l.person?.name ?? '',
        contactId: l.person?.id,
        note: l.entry.note,
        entryKind: switch (kind) {
          SpokenKind.customerDebt || SpokenKind.traderPurchase => 'debt',
          SpokenKind.customerRepayment ||
          SpokenKind.traderPayment =>
            'repayment',
          SpokenKind.expense => 'expense',
          SpokenKind.income => 'payment',
        },
      ));
      result.fold((f) {
        failed = f;
        left.add(l);
      }, (_) {});
    }
    emit(failed == null
        ? state.copyWith(saving: false, saved: true, lines: const [])
        : state.copyWith(saving: false, lines: left, failure: failed));
  }
}
