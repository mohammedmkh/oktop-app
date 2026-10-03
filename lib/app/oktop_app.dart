import 'package:oktop_app/core/routes/app_router.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class OktopApp extends StatelessWidget {
  const OktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      theme: ThemeData(scaffoldBackgroundColor: AppColors.offWhite),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
