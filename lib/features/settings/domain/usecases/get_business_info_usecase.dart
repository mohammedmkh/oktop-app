import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';

class GetBusinessInfoUseCase {
  GetBusinessInfoUseCase({required this.repository});

  final SettingsRepository repository;

  Future<BusinessInfo> call() => repository.businessInfo();
}

class SaveMonthlyDebtLimitUseCase {
  SaveMonthlyDebtLimitUseCase({required this.repository});

  final SettingsRepository repository;

  Future<Either<Failure, void>> call(int minor) =>
      repository.saveMonthlyDebtLimit(minor);
}

class SaveHiddenCurrenciesUseCase {
  SaveHiddenCurrenciesUseCase({required this.repository});

  final SettingsRepository repository;

  Future<Either<Failure, void>> call(List<String> hidden) =>
      repository.saveHiddenCurrencies(hidden);
}
