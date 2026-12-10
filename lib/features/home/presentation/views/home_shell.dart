import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/views/customers_view.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'package:oktop_app/features/home/presentation/views/home_view.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_gate_cubit.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:oktop_app/features/reports/presentation/views/reports_view.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/settings/presentation/views/settings_view.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The signed-in app: the bottom navigation and the sync that runs while it is open.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _sync = getIt<SyncCubit>();
  final _gate = getIt<LedgerGateCubit>();
  var _index = 0;

  @override
  void initState() {
    super.initState();
    _gate.check(); // what is already on the phone may say it all, offline too
    _sync.start();
  }

  @override
  void dispose() {
    _sync.stop();
    _gate.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _gate),
        BlocProvider(create: (_) => getIt<CashBookCubit>()..load()),
        BlocProvider(create: (_) => getIt<LogoutCubit>()),
        BlocProvider(create: (_) => getIt<BusinessInfoCubit>()..load()),
      ],
      // a new business sets up its ledger first; look again after every sync, which may have brought the ledger
      child: MultiBlocListener(
        listeners: [
          BlocListener<SyncCubit, SyncState>(
            listenWhen: (a, b) => b.phase != SyncPhase.syncing,
            listener: (context, _) => _gate.check(),
          ),
          BlocListener<LedgerGateCubit, LedgerGate>(
            listener: (context, gate) {
              if (gate == LedgerGate.needsSetup) context.go('/ledger-setup');
            },
          ),
        ],
        child: Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              BlocProvider(
                create: (_) => getIt<CustomersListCubit>(),
                child:
                    CustomersView(onReports: () => setState(() => _index = 2)),
              ),
              const HomeView(),
              BlocProvider(
                create: (_) => getIt<ReportsCubit>(),
                child: const ReportsView(),
              ),
              const SettingsView(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: t.navDebts),
              NavigationDestination(
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: const Icon(Icons.account_balance_wallet),
                  label: t.navCash),
              NavigationDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  selectedIcon: const Icon(Icons.bar_chart_rounded),
                  label: t.navReports),
              NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  selectedIcon: const Icon(Icons.grid_view_rounded),
                  label: t.navMore),
            ],
          ),
        ),
      ),
    );
  }
}
