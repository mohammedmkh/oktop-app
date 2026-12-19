import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/voice_entry/domain/logic/sentence_parser.dart';

/// One line of the confirmation: what was read, with the person the vendor picked when the words fit several, or the
/// name of someone not in the book yet (added on save), and what the vendor may still change: the kind of entry when
/// the sentence did not say it, the date and the note.
class SentenceLine {
  const SentenceLine({
    required this.entry,
    this.picked,
    this.newName,
    this.asTrader,
    this.pickedKind,
    this.date,
    this.note,
    this.personal = false,
  });

  final SpokenEntry entry;
  final SpokenPerson? picked;

  /// The name of a person that is not in the book: he is created when the vendor confirms.
  final String? newName;

  /// Whether the new person is a trader (`null`: what the verb says).
  final bool? asTrader;

  /// What happened, chosen by the vendor when the sentence had no verb.
  final SpokenKind? pickedKind;

  /// `YYYY-MM-DD`, or `null` for today.
  final String? date;
  final String? note;

  /// A personal notebook (Z240): the verb alone says the direction, whatever the type of the person in the book.
  final bool personal;

  SpokenPerson? get person => picked ?? entry.person;

  /// A sentence of a name and an amount with no verb is most likely goods taken on credit («محمد 40 شكولاتة»): offered
  /// as a debt, and the vendor can change it.
  SpokenKind? get _base =>
      pickedKind ??
      entry.kind ??
      (entry.hundredths != null &&
              (picked != null ||
                  entry.person != null ||
                  entry.nameWords.trim().isNotEmpty)
          ? SpokenKind.customerDebt
          : null);

  /// Someone to be created: a name was said, and nobody in the book fits it.
  bool get isNew =>
      person == null &&
      entry.candidates.isEmpty &&
      (newName ?? entry.nameWords).trim().isNotEmpty &&
      (_base == null || _needsPerson(_base));

  String get name => (newName ?? entry.nameWords).trim();

  bool get newIsTrader =>
      !personal &&
      (asTrader ??
          (_base == SpokenKind.traderPurchase ||
              _base == SpokenKind.traderPayment));

  /// The kind after what the vendor chose and the type of the person (a customer or a trader, in the book or new).
  SpokenKind? get kind {
    final k = _base;
    if (k == null || personal) return k;
    final trader = person?.isTrader ?? (isNew ? newIsTrader : null);
    if (trader == null) return k;
    return switch (k) {
      SpokenKind.customerDebt ||
      SpokenKind.traderPurchase =>
        trader ? SpokenKind.traderPurchase : SpokenKind.customerDebt,
      SpokenKind.customerRepayment ||
      SpokenKind.traderPayment =>
        trader ? SpokenKind.traderPayment : SpokenKind.customerRepayment,
      _ => k,
    };
  }

  static bool _needsPerson(SpokenKind? k) =>
      k != null && k != SpokenKind.expense && k != SpokenKind.income;

  SentenceLine copyWith(
          {SpokenPerson? picked,
          String? newName,
          bool? asTrader,
          SpokenKind? pickedKind,
          String? date,
          String? note}) =>
      SentenceLine(
        entry: entry,
        picked: picked ?? this.picked,
        newName: newName ?? this.newName,
        asTrader: asTrader ?? this.asTrader,
        pickedKind: pickedKind ?? this.pickedKind,
        date: date ?? this.date,
        note: note ?? this.note,
        personal: personal,
      );

  /// What is written on the person. A customer's balance is what he owes, a trader's is what the vendor owes him, so the
  /// same sentence is written the other way round on a trader. In a personal notebook every person can be either side:
  /// «استلفت منه» on a customer is a repayment (his balance goes below zero: the vendor owes him).
  String? get entryKind {
    final k = kind;
    if (k == null) return null;
    if (personal) {
      final trader = person?.isTrader ?? false;
      return switch (k) {
        SpokenKind.customerDebt => trader ? 'repayment' : 'debt',
        SpokenKind.customerRepayment => trader ? 'debt' : 'repayment',
        SpokenKind.traderPurchase => trader ? 'debt' : 'repayment',
        SpokenKind.traderPayment => trader ? 'repayment' : 'debt',
        SpokenKind.expense => 'expense',
        SpokenKind.income => 'payment',
      };
    }
    return switch (k) {
      SpokenKind.customerDebt || SpokenKind.traderPurchase => 'debt',
      SpokenKind.customerRepayment || SpokenKind.traderPayment => 'repayment',
      SpokenKind.expense => 'expense',
      SpokenKind.income => 'payment',
    };
  }

  bool get ready =>
      kind != null &&
      entry.hundredths != null &&
      (!_needsPerson(kind) || person != null || isNew);
}

class SentenceState {
  const SentenceState({
    this.read = false,
    this.heard = '',
    this.lines = const [],
    this.saving = false,
    this.saved = false,
    this.failure,
  });

  /// A sentence was read (even if it held nothing).
  final bool read;

  /// What was said or typed, shown back to the vendor.
  final String heard;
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
        heard: heard,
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
    required this.addCustomerUseCase,
    required this.getNoteHistoryUseCase,
    required this.watchPersonalUseCase,
  }) : super(const SentenceState());

  final WatchCustomersUseCase watchCustomersUseCase;
  final GetEntryFormContextUseCase getEntryFormContextUseCase;
  final AddEntryUseCase addEntryUseCase;
  final AddCustomerUseCase addCustomerUseCase;
  final GetNoteHistoryUseCase getNoteHistoryUseCase;
  final WatchPersonalUseCase watchPersonalUseCase;
  var _personal = false;

  var _items = <String, CustomerItem>{};
  var _currency = '';
  var _exponents = <String, int>{};

  /// Customers and traders of the book, and the currencies the business offers.
  Future<void> load() async {
    final customers = await watchCustomersUseCase(kind: 'customer').first;
    final traders = await watchCustomersUseCase(kind: 'trader').first;
    final form = await getEntryFormContextUseCase();
    _personal = await watchPersonalUseCase().first;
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
    final entries = SentenceParser.parse(text, _people, personal: _personal);
    emit(SentenceState(read: true, heard: text.trim(), lines: [
      for (final e in entries) SentenceLine(entry: e, personal: _personal)
    ]));
  }

  void _set(int index, SentenceLine Function(SentenceLine) f) {
    final lines = [...state.lines];
    lines[index] = f(lines[index]);
    emit(state.copyWith(lines: lines, clearFailure: true));
  }

  void pick(int index, SpokenPerson person) =>
      _set(index, (l) => l.copyWith(picked: person));

  /// The vendor's past notes for this line, to offer while he writes a note (the same ones the entry form offers).
  Future<List<String>> noteHistory(SentenceLine l) {
    final k = l.kind;
    final person =
        k != null && k != SpokenKind.expense && k != SpokenKind.income;
    return getNoteHistoryUseCase(person: person, contactId: l.person?.id);
  }

  void setKind(int index, SpokenKind kind) =>
      _set(index, (l) => l.copyWith(pickedKind: kind));

  void setNewName(int index, String name) =>
      _set(index, (l) => l.copyWith(newName: name));

  void setAsTrader(int index, bool trader) =>
      _set(index, (l) => l.copyWith(asTrader: trader));

  void setDate(int index, String date) =>
      _set(index, (l) => l.copyWith(date: date));

  void setNote(int index, String note) =>
      _set(index, (l) => l.copyWith(note: note));

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get today => _day(DateTime.now());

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
    final item = p == null ? null : _items[p.id];
    if (item == null && !l.isNew) return null;
    final currency = currencyOf(l);
    // a person not in the book yet starts from nothing
    final now = item == null
        ? 0
        : item.balances
            .where((b) => b.currency == currency)
            .fold<int>(0, (s, b) => s + b.amount);
    final up = l.entryKind == 'debt';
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
    final left = <SentenceLine>[];
    Failure? failed;
    // the same new person named in two lines is created once
    final created = <String, String>{};
    for (final l in state.lines) {
      if (failed != null) {
        left.add(l);
        continue;
      }
      var contactId = l.person?.id;
      var name = l.person?.name ?? '';
      if (l.isNew) {
        name = l.name;
        final key = '${l.newIsTrader}|$name';
        if (created.containsKey(key)) {
          contactId = created[key];
        } else {
          final made = await addCustomerUseCase(
              name: name, kind: l.newIsTrader ? 'trader' : 'customer');
          Failure? bad;
          made.fold((f) => bad = f, (id) => contactId = id);
          if (bad != null) {
            failed = bad;
            left.add(l);
            continue;
          }
          created[key] = contactId!;
        }
      }
      final result = await addEntryUseCase(NewEntry(
        businessDate: l.date ?? today,
        amount: minorOf(l),
        currency: currencyOf(l),
        name: name,
        contactId: contactId,
        note: l.note ?? l.entry.note,
        entryKind: l.entryKind!,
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
