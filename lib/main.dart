import 'package:oktop_app/app/oktop_app.dart';
import 'package:oktop_app/core/database/cache/cache_helper.dart';
import 'package:oktop_app/core/functions/check_state_changes.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  setupServiceLocator();
  await getIt<CacheHelper>().init();
  checkStateChanges();
  runApp(const OktopApp());
}
