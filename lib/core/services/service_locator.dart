import 'package:oktop_app/features/app_lock/presentation/app_lock_injection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_config.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/auth_interceptor.dart';
import 'package:oktop_app/core/database/api/dio_consumer.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/services/device_id_provider.dart';
import 'package:oktop_app/core/services/session_events.dart';
import 'package:oktop_app/features/auth/presentation/auth_injection.dart';
import 'package:oktop_app/features/capture/presentation/capture_injection.dart';
import 'package:oktop_app/features/currencies/presentation/currencies_injection.dart';
import 'package:oktop_app/features/customers/presentation/customers_injection.dart';
import 'package:oktop_app/features/entries/presentation/entries_injection.dart';
import 'package:oktop_app/features/home/presentation/home_injection.dart';
import 'package:oktop_app/features/ledger_setup/presentation/ledger_setup_injection.dart';
import 'package:oktop_app/features/settings/presentation/settings_injection.dart';
import 'package:oktop_app/features/reports/presentation/reports_injection.dart';
import 'package:oktop_app/features/reminders/presentation/reminders_injection.dart';
import 'package:oktop_app/features/shop/presentation/shop_injection.dart';
import 'package:oktop_app/features/voice_entry/presentation/voice_entry_injection.dart';
import 'package:oktop_app/features/backup/presentation/backup_injection.dart';
import 'package:oktop_app/features/sync/presentation/sync_injection.dart';
import 'package:oktop_app/features/notifications/presentation/notifications_injection.dart';

final getIt = GetIt.instance;

/// The name of the Dio that has no interceptors (it refreshes the session and retries a request).
const plainDio = 'plainDio';

void setupServiceLocator() {
  // 1. Core & External Dependencies (shared by the whole app)
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));
  getIt.registerSingleton<CacheHelper>(CacheHelper());
  getIt
      .registerLazySingleton<DeviceIdProvider>(() => DeviceIdProvider(getIt()));
  getIt.registerLazySingleton<TokenStore>(() => SecureTokenStore());
  getIt.registerLazySingleton<SessionEvents>(() => SessionEvents());
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase.onDevice());

  // 2. HTTP: one Dio with the session interceptor, one plain Dio for the interceptor itself
  getIt.registerLazySingleton<Dio>(
    () => Dio(ApiConfig.dioOptions)
      ..interceptors.add(
        AuthInterceptor(
          tokens: getIt(),
          plain: getIt<Dio>(instanceName: plainDio),
          session: getIt(),
        ),
      ),
  );
  getIt.registerLazySingleton<Dio>(() => Dio(ApiConfig.dioOptions),
      instanceName: plainDio);
  getIt.registerLazySingleton<ApiConsumer>(() => DioConsumer(dio: getIt()));

  // 3. Features Injections: add each new feature's function here
  initSyncDependencies();
  initCurrenciesDependencies();
  initAuthDependencies();
  initLedgerSetupDependencies();
  initEntriesDependencies();
  initCustomersDependencies();
  initSettingsDependencies();
  initHomeDependencies();
  initCaptureDependencies();
  initRemindersDependencies();
  initReportsDependencies();
  initShopDependencies();
  initBackupDependencies();
  initNotificationsDependencies();
  initAppLockDependencies();
  initVoiceEntryDependencies();
}
