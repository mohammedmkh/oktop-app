import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oktop_app/app/oktop_app.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // the app is portrait only; turning the phone never rotates it
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  setupServiceLocator();
  await getIt<CacheHelper>().init();
  // the first read of the secure storage is slow; do it while the launch screen is still showing
  await getIt<TokenStore>().refreshToken;
  // numbers kept the local way take the business's dialling code (Z229)
  await getIt<SyncStateStore>().loadHomeDialCode();
  // local notifications are prepared early; the future reminders are scheduled again (a restart clears them)
  try {
    await getIt<ReminderScheduler>().init();
    await getIt<RemindersRepository>().rescheduleAll();
  } catch (_) {
    // reminders are a convenience: never block the app
  }
  runApp(const OktopApp());
}
