import 'package:oktop_app/core/database/api/api_config.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class SettingsRepositoryImpl extends SettingsRepository {
  SettingsRepositoryImpl({required this.db, required this.state});

  final AppDatabase db;
  final SyncStateStore state;

  @override
  Future<BusinessInfo> businessInfo() async {
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    final settings = await state.readJson(SyncStateStore.settingsKey);
    final ledger = await (db.select(db.ledgers)..limit(1)).getSingleOrNull();
    final support = await state.readJson(SyncStateStore.supportKey);
    final tenantName = tenant is Map ? tenant['name'] as String? : null;
    final businessName =
        settings is Map ? settings['businessName'] as String? : null;
    return BusinessInfo(
      name: (businessName != null && businessName.isNotEmpty)
          ? businessName
          : (tenantName ?? ''),
      ledgerType: ledger?.type,
      currency: tenant is Map ? tenant['currency'] as String? ?? '' : '',
      localWindowDays: await state.localWindowDays,
      appVersion: ApiConfig.appVersion,
      supportWhatsapp:
          support is Map ? support['whatsapp']?.toString() ?? '' : '',
    );
  }
}
