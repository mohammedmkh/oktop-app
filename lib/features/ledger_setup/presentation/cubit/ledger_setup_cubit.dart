import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/currencies/domain/usecases/currencies_usecases.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/usecases/ledger_setup_usecases.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_state.dart';

/// The first-run setup of a business: the currencies (chosen on the same screen, saved as they are ticked) and the cash
/// in the drawer. Every business gets the same notebook (income, expense, debts), so there is no type to choose.
class LedgerSetupCubit extends Cubit<LedgerSetupState> {
  final SetupLedgerUseCase setupLedgerUseCase;
  final SaveOpeningCashUseCase saveOpeningCashUseCase;
  final WatchCurrenciesUseCase watchCurrenciesUseCase;

  LedgerSetupCubit({
    required this.setupLedgerUseCase,
    required this.saveOpeningCashUseCase,
    required this.watchCurrenciesUseCase,
  }) : super(const LedgerSetupState());

  void setOpening(String currency, String text) =>
      emit(state.copyWith(opening: {...state.opening, currency: text}));

  /// Saves the cash the vendor typed (only for the currencies he kept), then sets the notebook up. After a failure the
  /// typed values stay for another try.
  Future<void> submit() async {
    if (state.submitting) return;
    emit(state.copyWith(submitting: true, clearFailure: true));
    final currencies = await watchCurrenciesUseCase().first;
    final opening = <String, int>{};
    for (final code in currencies.chosen) {
      final minor = Money.parse(state.opening[code] ?? '',
          exponent: currencies.exponentOf(code));
      if (minor != null && minor > 0) opening[code] = minor;
    }
    if (opening.isNotEmpty) {
      final saved = await saveOpeningCashUseCase(opening);
      if (saved.isLeft()) {
        emit(state.copyWith(
            submitting: false,
            failureCode: saved.fold((f) => f.code, (_) => null)));
        return;
      }
    }
    final result = await setupLedgerUseCase(const SetupDraft(
      type: LedgerType.payments,
      showTime: false,
      renamed: {},
      hidden: {},
      extra: [],
    ));
    result.fold(
      (failure) =>
          emit(state.copyWith(submitting: false, failureCode: failure.code)),
      (_) => emit(state.copyWith(submitting: false, done: true)),
    );
  }
}
