import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';
import 'package:oktop_app/features/customers/domain/logic/statement.dart';
import 'package:oktop_app/features/customers/domain/usecases/statement_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/statement_state.dart';
import 'package:oktop_app/features/entries/domain/logic/local_window.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

/// One person's statement: the period, then the PDF. It stays on the same screen while it is prepared.
class StatementCubit extends Cubit<StatementState> {
  StatementCubit({
    required this.collectStatementEntriesUseCase,
    required this.writeStatementUseCase,
    required this.getLocalWindowDaysUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const StatementState()) {
    choose(StatementPreset.month);
    getLocalWindowDaysUseCase().then((days) {
      if (isClosed) return;
      emit(state.copyWith(
          firstDayOnPhone: LocalWindow(days: days, today: _clock()).firstDay));
    });
  }

  final CollectStatementEntriesUseCase collectStatementEntriesUseCase;
  final WriteStatementUseCase writeStatementUseCase;
  final GetLocalWindowDaysUseCase getLocalWindowDaysUseCase;
  final DateTime Function() _clock;

  /// Grows with every start and every cancel: an answer of an older run is thrown away.
  var _run = 0;

  /// The oldest day the date fields offer.
  static final firstDate = DateTime(2015);

  String get today => _iso(_clock());

  void choose(StatementPreset preset) {
    final now = _clock();
    final from = switch (preset) {
      StatementPreset.month => _iso(DateTime(now.year, now.month - 1, now.day)),
      // 90 days, not three calendar months: it stays inside the phone's days, so it works without internet
      StatementPreset.quarter =>
        _iso(DateTime(now.year, now.month, now.day - 90)),
      StatementPreset.all => null,
      StatementPreset.custom => state.from,
    };
    emit(state.copyWith(
        preset: preset, from: from, clearFrom: from == null, to: _iso(now)));
  }

  void setFrom(DateTime day) => emit(state.copyWith(
      preset: StatementPreset.custom, from: _iso(day), clearFailure: true));

  void setTo(DateTime day) => emit(state.copyWith(
      preset: StatementPreset.custom, to: _iso(day), clearFailure: true));

  /// [document] puts the screen's words around the numbers.
  Future<void> prepare(
      CustomerItem person,
      StatementDocument Function(List<CurrencyStatement> currencies)
          document) async {
    final run = ++_run;
    bool stale() => isClosed || run != _run;
    final from = state.from;
    final to = state.to;
    emit(state.copyWith(
        step: StatementStep.preparing, done: 0, total: 0, clearFailure: true));
    final collected = await collectStatementEntriesUseCase(
        contactId: person.id,
        from: from,
        cancelled: stale,
        onProgress: (done, total) {
          if (!stale()) emit(state.copyWith(done: done, total: total));
        });
    if (stale()) return;
    final entries = collected.fold((failure) {
      emit(state.copyWith(
          step: StatementStep.choosing, failureCode: failure.code));
      return null;
    }, (entries) => entries);
    if (entries == null) return;
    final written = await writeStatementUseCase(document(buildStatement(
        balances: person.balances, entries: entries, from: from, to: to)));
    if (stale()) return;
    written.fold(
      (failure) => emit(state.copyWith(
          step: StatementStep.choosing, failureCode: failure.code)),
      (path) => emit(state.copyWith(step: StatementStep.ready, path: path)),
    );
  }

  /// Stops preparing, or goes back from the ready report to choose another period.
  void back() {
    _run++;
    emit(state.copyWith(step: StatementStep.choosing));
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
