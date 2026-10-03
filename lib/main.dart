import 'package:flutter/material.dart';
import 'package:oktop_app/app/oktop_app.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/services/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  await getIt<CacheHelper>().init();
  runApp(const OktopApp());
}
