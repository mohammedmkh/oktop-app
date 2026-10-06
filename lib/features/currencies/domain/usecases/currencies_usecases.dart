import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/currencies/domain/entities/currency_settings.dart';
import 'package:oktop_app/features/currencies/domain/repositories/currencies_repository.dart';

class WatchCurrenciesUseCase {
  WatchCurrenciesUseCase({required this.repository});

  final CurrenciesRepository repository;

  Stream<CurrencySettings> call() => repository.watch();
}

class SaveCurrenciesUseCase {
  SaveCurrenciesUseCase({required this.repository});

  final CurrenciesRepository repository;

  Future<Either<Failure, void>> call(List<String> chosen) =>
      repository.save(chosen);
}

class SaveOpeningCashUseCase {
  SaveOpeningCashUseCase({required this.repository});

  final CurrenciesRepository repository;

  Future<Either<Failure, void>> call(Map<String, int> opening) =>
      repository.saveOpeningCash(opening);
}
