import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/dio_consumer.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/features/auth/presentation/auth_injection.dart'; // استدعاء ملف الـ Auth
import 'package:oktop_app/features/home/presentation/home_injection.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // 1. Core & External Dependencies (الأدوات العامة التي يشترك بها كل التطبيق)
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());

  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(getIt()), // سيقوم بحقن الـ Connectivity تلقائياً
  );

  getIt.registerSingleton<CacheHelper>(
    CacheHelper(),
  );

  getIt.registerLazySingleton<Dio>(() => Dio());

// 2. تسجيل الـ ApiConsumer وحقن الـ Dio داخله
  getIt.registerLazySingleton<ApiConsumer>(() => DioConsumer(dio: getIt()));

  // 2. Features Injections (حقن الفيتشرات المنفصلة)
  initAuthDependencies(); // استدعاء حقن الـ Auth

  // لاحقاً عندما تعمل فيتشر جديدة، فقط أضف دالتها هنا:
  initHomeDependencies(); // استدعاء حقن الـ Home

  // initSettingsDependencies();
}
