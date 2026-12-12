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
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_cubit.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_layout_cubit.dart';
import 'package:oktop_app/features/shop/presentation/views/sales_view.dart';
import 'package:oktop_app/features/shop/presentation/views/stock_view.dart';
import 'package:oktop_app/features/sync/presentation/cubit/subscription_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/features/sync/presentation/widgets/subscription_banner.dart';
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
  final _layout = getIt<ShopLayoutCubit>()..load();
  final _day = getIt<ShopDayCubit>();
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
    _layout.close();
    _day.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _gate),
        BlocProvider.value(value: _layout),
        BlocProvider.value(value: _day),
        BlocProvider(create: (_) => getIt<CashBookCubit>()..load()),
        BlocProvider(create: (_) => getIt<LogoutCubit>()),
        BlocProvider(create: (_) => getIt<BusinessInfoCubit>()..load()),
        BlocProvider(create: (_) => getIt<SubscriptionCubit>()),
      ],
      // a new business sets up its ledger first; look again after every sync, which may have brought the ledger
      child: MultiBlocListener(
        listeners: [
          BlocListener<SyncCubit, SyncState>(
            listenWhen: (a, b) => b.phase != SyncPhase.syncing,
            listener: (context, _) {
              _gate.check();
              _layout
                  .load(); // the operator may have turned the extended notebook on or off
            },
          ),
          BlocListener<ShopLayoutCubit, ShopLayout?>(
            listener: (context, layout) {
              setState(() => _index = 0);
              if (layout != null) _day.load();
            },
          ),
          BlocListener<LedgerGateCubit, LedgerGate>(
            listener: (context, gate) {
              if (gate == LedgerGate.needsSetup) context.go('/ledger-setup');
            },
          ),
        ],
        child: BlocBuilder<ShopLayoutCubit, ShopLayout?>(
          builder: (context, layout) {
            final tabs = _tabs(layout);
            final index = _index < tabs.length ? _index : 0;
            return Scaffold(
              body: IndexedStack(
                index: index,
                children: [for (final tab in tabs) _page(tab, tabs)],
              ),
              // the subscription's line sits above the menu, so every tab shows it
              bottomNavigationBar: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SubscriptionBanner(),
                  NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    destinations: [
                      for (final tab in tabs) _destination(tab, t)
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _page(_Tab tab, List<_Tab> tabs) => switch (tab) {
        _Tab.debts => BlocProvider(
            create: (_) => getIt<CustomersListCubit>(),
            child: CustomersView(onReports: () {
              final i = tabs.indexOf(_Tab.reports);
              if (i >= 0) {
                setState(() => _index = i);
              } else {
                context.push('/reportsPage');
              }
            }),
          ),
        _Tab.cash => const HomeView(),
        _Tab.reports => BlocProvider(
            create: (_) => getIt<ReportsCubit>(), child: const ReportsView()),
        _Tab.sales => const SalesView(),
        _Tab.stock => const StockView(),
        _Tab.more => const SettingsView(),
      };
}

/// A screen of the bottom menu.
enum _Tab { debts, cash, reports, sales, stock, more }

/// The simple notebook keeps its menu; the extended one shows the shop first, in the layout the vendor chose (Z210).
List<_Tab> _tabs(ShopLayout? layout) => switch (layout) {
      null => const [_Tab.debts, _Tab.cash, _Tab.reports, _Tab.more],
      ShopLayout.withStock => const [
          _Tab.sales,
          _Tab.stock,
          _Tab.debts,
          _Tab.more
        ],
      ShopLayout.withoutStock => const [
          _Tab.debts,
          _Tab.sales,
          _Tab.reports,
          _Tab.more
        ],
    };

NavigationDestination _destination(_Tab tab, AppLocalizations t) =>
    switch (tab) {
      _Tab.debts => NavigationDestination(
          icon: const Icon(Icons.menu_book_outlined),
          selectedIcon: const Icon(Icons.menu_book),
          label: t.navDebts),
      _Tab.cash => NavigationDestination(
          icon: const Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: const Icon(Icons.account_balance_wallet),
          label: t.navCash),
      _Tab.reports => NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          selectedIcon: const Icon(Icons.bar_chart_rounded),
          label: t.navReports),
      _Tab.sales => NavigationDestination(
          icon: const Icon(Icons.point_of_sale_outlined),
          selectedIcon: const Icon(Icons.point_of_sale),
          label: t.navSales),
      _Tab.stock => NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined),
          selectedIcon: const Icon(Icons.inventory_2),
          label: t.navStock),
      _Tab.more => NavigationDestination(
          icon: const Icon(Icons.grid_view_outlined),
          selectedIcon: const Icon(Icons.grid_view_rounded),
          label: t.navMore),
    };
