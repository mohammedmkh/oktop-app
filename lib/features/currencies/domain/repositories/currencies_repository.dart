import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/currencies/domain/entities/currency_settings.dart';

abstract class CurrenciesRepository {
  /// The currencies as the phone knows them (works offline).
  Future<CurrencySettings> read();

  /// Kept current as the phone's data changes.
  Stream<CurrencySettings> watch();

  /// Choose the currencies (at most [maxBusinessCurrencies]) and the default (`chosen` first). Needs internet.
  /// Failure codes: `VALIDATION_FAILED`, `CURRENCY_NOT_ENABLED`, `NETWORK_ERROR`...
  Future<Either<Failure, void>> save(List<String> chosen);

  /// The cash the vendor started with, per currency (minor units; a currency with 0 or none is left out). Needs internet.
  Future<Either<Failure, void>> saveOpeningCash(Map<String, int> opening);

  /// The opening cash as the phone knows it.
  Future<Map<String, int>> openingCash();
}
