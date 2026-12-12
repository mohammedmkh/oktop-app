import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/limit_info.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

enum EntryFormPhase { loading, ready, saving, saved }

/// The longest text an extra column or a note may hold (the server's limits).
const maxFieldText = 500;

class EntryFormState {
  const EntryFormState({
    this.phase = EntryFormPhase.loading,
    this.context,
    this.editingId,
    this.amount,
    this.currency = '',
    this.date = '',
    this.time,
    this.name = '',
    this.phone = '',
    this.contactId,
    this.channelId,
    this.status = 'confirmed',
    this.note = '',
    this.fields = const {},
    this.entryKind = 'payment',
    this.suggestions = const [],
    this.failureCode,
    this.limitInfo,
    this.rate = '',
    this.noteHistory = const [],
  });

  final EntryFormPhase phase;
  final EntryFormContext? context;

  /// Set when an existing entry is being edited.
  final String? editingId;

  /// Minor units of [currency]; `null` while not a valid amount.
  final int? amount;
  final String currency;

  /// `YYYY-MM-DD`
  final String date;

  /// Time of day, when the ledger records one.
  final DateTime? time;
  final String name;
  final String phone;
  final String? contactId;
  final String? channelId;
  final String status;
  final String note;
  final Map<String, String> fields;

  /// `payment` (cash income), `expense`, `debt` or `repayment`.
  final String entryKind;
  final List<KnownContact> suggestions;
  final String? failureCode;

  /// Set when the plan's cap on entries was reached: nothing was recorded.
  final LimitInfo? limitInfo;

  /// The day's rate of a foreign [currency] (books units per one unit), as typed.
  final String rate;

  /// The vendor's past notes, offered while the note is typed.
  final List<String> noteHistory;

  /// A new entry in another currency than the business's asks for the day's rate (Z212).
  bool get needsRate =>
      !isEditing && context != null && currency != context!.currency;

  bool get rateValid =>
      RegExp(r'^\d{1,10}(\.\d{1,8})?$').hasMatch(rate) &&
      (double.tryParse(rate) ?? 0) > 0;

  /// A debt or a repayment belongs to a customer.
  bool get needsCustomer => entryKind == 'debt' || entryKind == 'repayment';

  bool get isExpense => entryKind == 'expense';

  bool get isEditing => editingId != null;

  /// The amount is a positive number, a debts entry has its customer, and no text is too long.
  bool get canSubmit =>
      phase == EntryFormPhase.ready &&
      amount != null &&
      amount! > 0 &&
      date.isNotEmpty &&
      (!needsCustomer || name.trim().isNotEmpty) &&
      note.length <= maxFieldText &&
      (!needsRate || rateValid) &&
      fields.values.every((v) => v.length <= maxFieldText);

  EntryFormState copyWith({
    EntryFormPhase? phase,
    EntryFormContext? context,
    String? editingId,
    int? amount,
    bool clearAmount = false,
    String? currency,
    String? date,
    DateTime? time,
    String? name,
    String? phone,
    String? contactId,
    bool clearContact = false,
    String? channelId,
    bool clearChannel = false,
    String? status,
    String? note,
    Map<String, String>? fields,
    String? entryKind,
    List<KnownContact>? suggestions,
    String? failureCode,
    LimitInfo? limitInfo,
    bool clearFailure = false,
    String? rate,
    List<String>? noteHistory,
  }) =>
      EntryFormState(
        phase: phase ?? this.phase,
        context: context ?? this.context,
        editingId: editingId ?? this.editingId,
        amount: clearAmount ? null : (amount ?? this.amount),
        currency: currency ?? this.currency,
        date: date ?? this.date,
        time: time ?? this.time,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        contactId: clearContact ? null : (contactId ?? this.contactId),
        channelId: clearChannel ? null : (channelId ?? this.channelId),
        status: status ?? this.status,
        note: note ?? this.note,
        fields: fields ?? this.fields,
        entryKind: entryKind ?? this.entryKind,
        suggestions: suggestions ?? this.suggestions,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        limitInfo: clearFailure ? null : (limitInfo ?? this.limitInfo),
        rate: rate ?? this.rate,
        noteHistory: noteHistory ?? this.noteHistory,
      );
}

/// Adding an entry by hand, or editing one. The form is built from the ledger's columns.
class EntryFormCubit extends Cubit<EntryFormState> {
  final GetEntryFormContextUseCase getEntryFormContextUseCase;
  final FindContactsUseCase findContactsUseCase;
  final GetNoteHistoryUseCase getNoteHistoryUseCase;
  final AddEntryUseCase addEntryUseCase;
  final EditEntryUseCase editEntryUseCase;
  final DateTime Function() _clock;

  EntryFormCubit({
    required this.getEntryFormContextUseCase,
    required this.findContactsUseCase,
    required this.getNoteHistoryUseCase,
    required this.addEntryUseCase,
    required this.editEntryUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const EntryFormState());

  EntryRecord? _original;

  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// A new entry. [kind] is `payment` (cash income), `expense`, `debt` or `repayment`.
  /// [contact] and [amount] (minor units) come from the customer's screen: a debt or a repayment for them.
  Future<void> startNew(
      {String kind = 'payment',
      KnownContact? contact,
      int? amount,
      String? currency}) async {
    final context = await getEntryFormContextUseCase();
    final notes = await getNoteHistoryUseCase(
        person: kind == 'debt' || kind == 'repayment', contactId: contact?.id);
    emit(EntryFormState(
      phase: EntryFormPhase.ready,
      context: context,
      currency: currency ?? context.currency,
      rate: context.lastRates[currency ?? context.currency] ?? '',
      date: iso(_clock()),
      time: context.showTime ? _clock() : null,
      entryKind: switch (kind) {
        'debt' || 'repayment' || 'expense' => kind,
        _ => 'payment',
      },
      // from a customer's screen: a debt or a repayment for them, a full repayment with its amount
      contactId: contact?.id,
      name: contact?.name ?? '',
      phone: contact?.phone ?? '',
      amount: amount,
      noteHistory: notes,
    ));
  }

  /// An existing entry, to change.
  Future<void> startEdit(EntryRecord entry) async {
    _original = entry;
    final context = await getEntryFormContextUseCase();
    final notes = await getNoteHistoryUseCase(
        person: entry.entryKind == 'debt' || entry.entryKind == 'repayment',
        contactId: entry.contactId);
    emit(EntryFormState(
      phase: EntryFormPhase.ready,
      context: context,
      editingId: entry.id,
      amount: entry.amount,
      currency: entry.currency,
      date: entry.businessDate,
      name: entry.name,
      phone: entry.phone,
      contactId: entry.contactId,
      channelId: entry.channelId,
      status: entry.status,
      note: entry.note,
      fields: entry.fields,
      entryKind: entry.entryKind,
      noteHistory: notes,
    ));
  }

  void setAmountText(String text) {
    final exponent = state.context?.exponentOf(state.currency) ?? 2;
    final minor = Money.parse(text, exponent: exponent);
    emit(minor == null || minor <= 0
        ? state.copyWith(clearAmount: true)
        : state.copyWith(amount: minor));
  }

  void setCurrency(String code) => emit(state.copyWith(
      currency: code,
      clearAmount: true,
      rate: state.context?.lastRates[code] ?? ''));

  void setRate(String v) => emit(state.copyWith(rate: v.trim()));

  void setDate(String date) => emit(state.copyWith(date: date));

  void setTime(DateTime time) => emit(state.copyWith(time: time));

  void setPhone(String v) => emit(state.copyWith(phone: v));

  void setChannel(String? id) => emit(id == null
      ? state.copyWith(clearChannel: true)
      : state.copyWith(channelId: id));

  void setStatus(String v) => emit(state.copyWith(status: v));

  void setNote(String v) => emit(state.copyWith(note: v));

  Future<void> setEntryKind(String v) {
    emit(state.copyWith(entryKind: v));
    return _loadNotes();
  }

  /// The past notes of the side the entry is on now.
  Future<void> _loadNotes() async {
    final notes = await getNoteHistoryUseCase(
        person: state.needsCustomer, contactId: state.contactId);
    if (!isClosed) emit(state.copyWith(noteHistory: notes));
  }

  void setField(String key, String v) =>
      emit(state.copyWith(fields: {...state.fields, key: v}));

  /// Typing a name: the contact picked before no longer applies, and matching contacts are suggested.
  Future<void> setName(String v) async {
    emit(state.copyWith(name: v, clearContact: true));
    final found = await findContactsUseCase(v);
    // an answer for text that is no longer there is dropped
    if (state.name == v) emit(state.copyWith(suggestions: found));
  }

  Future<void> pickContact(KnownContact c) {
    emit(state.copyWith(
      name: c.name,
      phone: (c.phone ?? '').isEmpty ? state.phone : c.phone,
      contactId: c.id,
      suggestions: const [],
    ));
    return _loadNotes();
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(phase: EntryFormPhase.saving, clearFailure: true));
    final result = state.isEditing ? await _edit() : await _add();
    result.fold(
      (f) => emit(state.copyWith(
          phase: EntryFormPhase.ready,
          failureCode: f.code,
          limitInfo: LimitInfo.of(f))),
      (_) => emit(state.copyWith(phase: EntryFormPhase.saved)),
    );
  }

  Future<dynamic> _add() {
    final time = state.time;
    DateTime? occurredAt;
    if (time != null) {
      final day = DateTime.parse(state.date);
      occurredAt =
          DateTime(day.year, day.month, day.day, time.hour, time.minute);
    }
    return addEntryUseCase(NewEntry(
      businessDate: state.date,
      amount: state.amount!,
      currency: state.currency,
      occurredAt: occurredAt,
      name: state.name,
      phone: state.phone,
      contactId: state.contactId,
      channelId: state.channelId,
      status: state.status,
      note: state.note,
      fields: state.fields,
      entryKind: state.entryKind,
      rate: state.needsRate ? state.rate : null,
    ));
  }

  Future<dynamic> _edit() {
    final o = _original!;
    final changedFields = <String, String>{
      for (final key in {...o.fields.keys, ...state.fields.keys})
        if ((o.fields[key] ?? '').trim() != (state.fields[key] ?? '').trim())
          key: state.fields[key] ?? '',
    };
    return editEntryUseCase(
      o.id,
      EntryChanges(
        businessDate: state.date != o.businessDate ? state.date : null,
        amount: state.amount != o.amount ? state.amount : null,
        currency: state.currency != o.currency ? state.currency : null,
        name: state.name.trim() != o.name.trim() ? state.name : null,
        phone: state.phone.trim() != o.phone.trim() ? state.phone : null,
        contactId: state.contactId != o.contactId && state.contactId != null
            ? state.contactId
            : null,
        channelId: state.channelId != o.channelId ? state.channelId : null,
        clearChannel: state.channelId == null && o.channelId != null,
        note: state.note.trim() != o.note.trim() ? state.note : null,
        fields: changedFields.isEmpty ? null : changedFields,
      ),
    );
  }
}
