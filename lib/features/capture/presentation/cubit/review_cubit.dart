import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';

enum ReviewPhase { loading, ready, saving, saved, failed }

class ReviewState {
  const ReviewState({
    this.phase = ReviewPhase.loading,
    this.failureCode,
    this.page,
    this.rows = const [],
    this.context,
  });

  final ReviewPhase phase;
  final String? failureCode;
  final PageInfo? page;
  final List<ReviewRow> rows;
  final ReviewContext? context;

  bool get _debts => context?.debts ?? false;

  /// Lines that will be saved.
  int get saveCount =>
      rows.where((r) => r.selected && r.canSave(debts: _debts)).length;

  /// A line is on but cannot be saved (no amount, or no customer in a debts ledger): the screen points at it.
  bool rowNeedsFix(ReviewRow r) => r.selected && !r.canSave(debts: _debts);

  ReviewState copyWith({
    ReviewPhase? phase,
    String? failureCode,
    bool clearFailure = false,
    PageInfo? page,
    List<ReviewRow>? rows,
    ReviewContext? context,
  }) =>
      ReviewState(
        phase: phase ?? this.phase,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        page: page ?? this.page,
        rows: rows ?? this.rows,
        context: context ?? this.context,
      );
}

/// The review of one read page: the lines, the vendor's corrections, and saving.
class ReviewCubit extends Cubit<ReviewState> {
  final LoadResultUseCase loadResultUseCase;
  final GetReviewContextUseCase getReviewContextUseCase;
  final SavePageUseCase savePageUseCase;

  ReviewCubit({
    required this.loadResultUseCase,
    required this.getReviewContextUseCase,
    required this.savePageUseCase,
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

  void setName(int rowIndex, String v) =>
      _change(rowIndex, (r) => r.edit(name: v));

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
    if (id == null ||
        state.phase != ReviewPhase.ready ||
        state.saveCount == 0) {
      return;
    }
    emit(state.copyWith(phase: ReviewPhase.saving, clearFailure: true));
    final result = await savePageUseCase(captureId: id, rows: state.rows);
    result.fold(
      (failure) => emit(
          state.copyWith(phase: ReviewPhase.ready, failureCode: failure.pageCode)),
      (_) => emit(state.copyWith(phase: ReviewPhase.saved)),
    );
  }
}
