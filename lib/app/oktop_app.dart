import 'package:flutter/material.dart';
import 'package:oktop_app/core/routes/app_router.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

class OktopApp extends StatelessWidget {
  const OktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      theme: AppTheme.light(),
      // Arabic only for now; a second language is a new .arb file and one more locale here.
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
