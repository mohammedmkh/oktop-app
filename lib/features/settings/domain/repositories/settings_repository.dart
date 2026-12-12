import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';

abstract class SettingsRepository {
  Future<BusinessInfo> businessInfo();

  /// Sets the monthly debt limit (minor units, 0 = none) on the server, then on the phone's copy.
  Future<Either<Failure, void>> saveMonthlyDebtLimit(int minor);

  /// Which of the business's currencies the app should not offer.
  Future<Either<Failure, void>> saveHiddenCurrencies(List<String> hidden);
}
