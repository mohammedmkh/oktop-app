import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/currencies/domain/entities/currency_settings.dart';
import 'package:oktop_app/features/currencies/domain/usecases/currencies_usecases.dart';

class CurrenciesState {
  const CurrenciesState({this.settings, this.saving = false, this.failureCode});

  /// `null` until the first read.
  final CurrencySettings? settings;
  final bool saving;
  final String? failureCode;
}

/// The vendor's currencies: choose up to three and the default (the first). The server keeps the list; the phone's copy
/// follows as soon as the server accepts it.
class CurrenciesCubit extends Cubit<CurrenciesState> {
  CurrenciesCubit({
    required this.watchCurrenciesUseCase,
    required this.saveCurrenciesUseCase,
  }) : super(const CurrenciesState()) {
    _subscription = watchCurrenciesUseCase().listen((s) =>
        emit(CurrenciesState(settings: s, failureCode: state.failureCode)));
  }

  final WatchCurrenciesUseCase watchCurrenciesUseCase;
  final SaveCurrenciesUseCase saveCurrenciesUseCase;
  StreamSubscription<CurrencySettings>? _subscription;

  /// Adds [code], or removes it. The default cannot be removed (make another one the default first); at most
  /// [maxBusinessCurrencies].
  Future<void> toggle(String code) async {
    final s = state.settings;
    if (s == null || state.saving) return;
    final chosen = [...s.chosen];
    if (chosen.contains(code)) {
      if (chosen.first == code || chosen.length == 1) return;
      chosen.remove(code);
    } else {
      if (chosen.length >= maxBusinessCurrencies) return;
      chosen.add(code);
    }
    await _save(chosen);
  }

  /// Makes [code] (one of the chosen) the default: it moves first.
  Future<void> makeDefault(String code) async {
    final s = state.settings;
    if (s == null || state.saving || !s.chosen.contains(code)) return;
    await _save([code, ...s.chosen.where((c) => c != code)]);
  }

  Future<void> _save(List<String> chosen) async {
    emit(CurrenciesState(settings: state.settings, saving: true));
    final result = await saveCurrenciesUseCase(chosen);
    if (isClosed) return;
    // read what the phone holds now, so the next tap works from the saved list
    final fresh = await watchCurrenciesUseCase().first;
    if (isClosed) return;
    emit(CurrenciesState(
        settings: fresh, failureCode: result.fold((f) => f.code, (_) => null)));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
