import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/usecases/ledger_setup_usecases.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_state.dart';

class LedgerSetupCubit extends Cubit<LedgerSetupState> {
  final SetupLedgerUseCase setupLedgerUseCase;

  LedgerSetupCubit({required this.setupLedgerUseCase})
      : super(const LedgerSetupState());

  var _nextExtraId = 0;

  /// Choosing a type starts from its default columns; going back forgets what was typed.
  void pickType(LedgerType type) => emit(LedgerSetupState(type: type));

  void back() => emit(const LedgerSetupState());

  void rename(String key, String label) =>
      emit(state.copyWith(renamed: {...state.renamed, key: label}));

  void setHidden(String key, bool hidden) {
    final next = {...state.hidden};
    hidden ? next.add(key) : next.remove(key);
    emit(state.copyWith(hidden: next));
  }

  void setShowTime(bool value) => emit(state.copyWith(showTime: value));

  void addExtra() {
    if (!state.canAddExtra) return;
    emit(state
        .copyWith(extra: [...state.extra, ExtraDraft(_nextExtraId++, '')]));
  }

  void renameExtra(int id, String label) => emit(state.copyWith(extra: [
        for (final e in state.extra) e.id == id ? ExtraDraft(id, label) : e,
      ]));

  void removeExtra(int id) => emit(state.copyWith(extra: [
        for (final e in state.extra)
          if (e.id != id) e
      ]));

  /// Sends the choice once. After a success the screen leaves; after a failure the choices stay for another try.
  Future<void> submit() async {
    final type = state.type;
    if (type == null || !state.canSubmit) return;
    emit(state.copyWith(submitting: true, clearFailure: true));
    final result = await setupLedgerUseCase(SetupDraft(
      type: type,
      showTime: state.showTime,
      renamed: {
        for (final e in state.renamed.entries) e.key: e.value.trim(),
      },
      hidden: state.hidden,
      extra: [for (final e in state.extra) e.label.trim()],
    ));
    result.fold(
      (failure) =>
          emit(state.copyWith(submitting: false, failureCode: failure.code)),
      (_) => emit(state.copyWith(submitting: false, done: true)),
    );
  }
}
