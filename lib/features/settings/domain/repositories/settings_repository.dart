import 'package:oktop_app/features/settings/domain/entities/business_info.dart';

abstract class SettingsRepository {
  Future<BusinessInfo> businessInfo();
}
