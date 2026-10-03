import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';

class GetBusinessInfoUseCase {
  GetBusinessInfoUseCase({required this.repository});

  final SettingsRepository repository;

  Future<BusinessInfo> call() => repository.businessInfo();
}
