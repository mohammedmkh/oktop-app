import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _NoApi extends Fake implements ApiConsumer {}

class _NoNet extends Fake implements NetworkInfo {}

void main() {
  test('the business name may arrive as one text per language, and the settings screen still reads it', () async {
    final db = AppDatabase.inMemory();
    final state = SyncStateStore(db);
    await state.writeJson(SyncStateStore.tenantKey, {'id': 't', 'name': 'Shop', 'currency': 'ILS'});
    await state.writeJson(SyncStateStore.settingsKey, {
      'businessName': {'ar': 'متجر أبو سامي', 'en': 'Abu Sami'},
      'monthlyDebtLimit': 30000,
    });
    final info = await SettingsRepositoryImpl(db: db, state: state, api: _NoApi(), networkInfo: _NoNet()).businessInfo();
    expect(info.name, 'متجر أبو سامي');
    expect(info.monthlyDebtLimit, 30000);
    await db.close();
  });
}
