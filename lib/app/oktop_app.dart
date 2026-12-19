import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/routes/app_router.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:oktop_app/features/app_lock/presentation/widgets/app_lock_gate.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

class OktopApp extends StatelessWidget {
  const OktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // the sync status is the same on every screen: one cubit for the whole app
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SyncCubit>()),
        BlocProvider.value(value: getIt<AppLockCubit>()),
        BlocProvider.value(value: getIt<PersonalCubit>()),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
        theme: AppTheme.light(),
        // Arabic only for now; a second language is a new .arb file and one more locale here.
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        // over every screen and dialog
        builder: (context, child) => AppLockGate(child: child!),
      ),
    );
  }
}
