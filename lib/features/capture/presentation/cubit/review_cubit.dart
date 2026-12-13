import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/limit_info.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

enum ReviewPhase { loading, ready, saving, saved, failed }

class ReviewState {
  const ReviewState({
    this.phase = ReviewPhase.loading,
    this.failureCode,
    this.page,
    this.rows = const [],
    this.context,
    this.suggestions = const {},
    this.limitInfo,
  });

  final ReviewPhase phase;
  final String? failureCode;

  /// Set when the plan's cap on entries was reached: nothing was saved.
  final LimitInfo? limitInfo;
  final PageInfo? page;
  final List<ReviewRow> rows;
  final ReviewContext? context;

  /// The customers that match what was typed in a line's name, by row index (for the smart name field).
  final Map<int, List<KnownContact>> suggestions;

  bool get _debts => context?.debts ?? false;

  /// Lines that will be saved.
  int get saveCount => rows
      .where((r) => r.selected && r.canSave(debts: _debts) && r.confirmed)
      .length;

  /// Lines that are ready to be saved and wait only for the vendor's confirmation.
  int get awaitingCount =>
      rows.where((r) => r.awaitsConfirmation(debts: _debts)).length;

  /// Plain cash lines that wait for a tap (the "confirm all" button is for these only: a debt or a repayment is
  /// confirmed one by one).
  int get awaitingPlainCount => rows
      .where((r) => r.awaitsConfirmation(debts: _debts) && r.kind == 'payment')
      .length;

  /// Something to save, and nothing left unconfirmed.
  bool get canSaveNow => saveCount > 0 && awaitingCount == 0;

  /// A line is on but cannot be saved (no amount, or no customer in a debts ledger): the screen points at it.
  bool rowNeedsFix(ReviewRow r) => r.selected && !r.canSave(debts: _debts);

  ReviewState copyWith({
    ReviewPhase? phase,
    String? failureCode,
    bool clearFailure = false,
    PageInfo? page,
    List<ReviewRow>? rows,
    ReviewContext? context,
    Map<int, List<KnownContact>>? suggestions,
    LimitInfo? limitInfo,
    bool clearLimit = false,
  }) =>
      ReviewState(
        phase: phase ?? this.phase,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        page: page ?? this.page,
        rows: rows ?? this.rows,
        context: context ?? this.context,
        suggestions: suggestions ?? this.suggestions,
        limitInfo: clearLimit ? null : (limitInfo ?? this.limitInfo),
      );
}

/// The review of one read page: the lines, the vendor's corrections, and saving.
class ReviewCubit extends Cubit<ReviewState> {
  final LoadResultUseCase loadResultUseCase;
  final GetReviewContextUseCase getReviewContextUseCase;
  final SavePageUseCase savePageUseCase;
  final FindContactsUseCase? findContactsUseCase;

  ReviewCubit({
    required this.loadResultUseCase,
    required this.getReviewContextUseCase,
    required this.savePageUseCase,
    this.findContactsUseCase,
  }) : super(const ReviewState());

  String? _captureId;

  Future<void> load(String captureId) async {
    _captureId = captureId;
    emit(const ReviewState());
    final context = await getReviewContextUseCase();
    final result = await loadResultUseCase(captureId);
    result.fold(
      (failure) => emit(ReviewState(
          phase: ReviewPhase.failed,
          failureCode: failure.pageCode,
          context: context)),
      (r) => emit(ReviewState(
        phase: ReviewPhase.ready,
        context: context,
        page: r.page,
        rows: [
          for (final row in r.rows)
            ReviewRow.fromResult(row, pageDate: r.businessDate),
        ],
        // the customers a doubtful name could be, listed under it before the vendor types anything
        suggestions: {
          for (final row in r.rows)
            if (row.candidates.isNotEmpty)
              row.rowIndex: [
                for (final id in row.candidates)
                  ...context.contacts.where((c) => c.id == id),
              ],
        },
      )),
    );
  }

  void _change(int rowIndex, ReviewRow Function(ReviewRow) edit) => emit(
        state.copyWith(rows: [
          for (final r in state.rows) r.rowIndex == rowIndex ? edit(r) : r,
        ]),
      );

  void setSelected(int rowIndex, bool selected) =>
      _change(rowIndex, (r) => r.edit(selected: selected));

  /// Typing a name: the contact matched before no longer applies, and matching customers are suggested.
  Future<void> setName(int rowIndex, String v) async {
    _change(rowIndex, (r) => r.edit(name: v));
    final find = findContactsUseCase;
    if (find == null) return;
    final found = await find(v);
    if (isClosed) return;
    // an answer for text that is no longer there is dropped
    final now = state.rows.where((r) => r.rowIndex == rowIndex);
    if (now.isEmpty || now.first.name != v) return;
    emit(state.copyWith(suggestions: {...state.suggestions, rowIndex: found}));
  }

  /// The vendor picked one of the suggested customers: its name, phone and id fill the line.
  void pickContact(int rowIndex, KnownContact c) {
    _change(
        rowIndex,
        (r) => r.edit(
            name: c.name,
            phone: (c.phone ?? '').isEmpty ? null : c.phone,
            contactId: c.id));
    emit(state
        .copyWith(suggestions: {...state.suggestions, rowIndex: const []}));
  }

  /// What the line is: `payment` (cash income), `expense`, `debt` or `repayment`. Asks for the confirmation again.
  void setKind(int rowIndex, String kind) =>
      _change(rowIndex, (r) => r.edit(kind: kind));

  void confirm(int rowIndex) =>
      _change(rowIndex, (r) => r.edit(confirmed: true));

  /// Confirms every plain cash line that waits for a tap; debts, repayments and expenses stay one by one.
  void confirmAllPlain() => emit(state.copyWith(rows: [
        for (final r in state.rows)
          r.awaitsConfirmation(debts: state._debts) && r.kind == 'payment'
              ? r.edit(confirmed: true)
              : r,
      ]));

  void setPhone(int rowIndex, String v) =>
      _change(rowIndex, (r) => r.edit(phone: v));

  void setNote(int rowIndex, String v) =>
      _change(rowIndex, (r) => r.edit(note: v));

  void setStatus(int rowIndex, String v) =>
      _change(rowIndex, (r) => r.edit(status: v));

  void setChannel(int rowIndex, String? id) => _change(rowIndex,
      (r) => id == null ? r.edit(clearChannel: true) : r.edit(channelId: id));

  /// The amount as typed; not a valid amount leaves the line without one.
  void setAmountText(int rowIndex, String text) => _change(rowIndex, (r) {
        final exponent = state.context?.exponents[r.currency] ?? 2;
        final minor = Money.parse(text, exponent: exponent);
        return (minor == null || minor <= 0)
            ? r.edit(clearAmount: true)
            : r.edit(amount: minor);
      });

  void setDate(int rowIndex, String date) =>
      _change(rowIndex, (r) => r.edit(businessDate: date));

  /// One date for every line (the suggestion for a page that looks dated wrong).
  void setDateForAll(String date) => emit(state.copyWith(rows: [
        for (final r in state.rows) r.edit(businessDate: date),
      ]));

  Future<void> save() async {
    final id = _captureId;
    if (id == null || state.phase != ReviewPhase.ready || !state.canSaveNow) {
      return;
    }
    emit(state.copyWith(
        phase: ReviewPhase.saving, clearFailure: true, clearLimit: true));
    final result = await savePageUseCase(captureId: id, rows: state.rows);
    result.fold(
      (failure) => emit(state.copyWith(
          phase: ReviewPhase.ready,
          failureCode: failure.pageCode,
          limitInfo: LimitInfo.of(failure))),
      (_) => emit(state.copyWith(phase: ReviewPhase.saved)),
    );
  }
}
