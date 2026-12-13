import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/capture/presentation/views/captures_view.dart';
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
import 'package:oktop_app/features/sync/presentation/widgets/catch_up_banner.dart';
import 'package:oktop_app/features/sync/presentation/widgets/catch_up_view.dart';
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

  /// The open tab; `null` = the first one. Kept by name: a tab can appear or go while the app is open.
  _Tab? _selected;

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
        BlocProvider(create: (_) => getIt<CapturesCubit>()),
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
              setState(() => _selected = null);
              if (layout != null) _day.load();
            },
          ),
          BlocListener<LedgerGateCubit, LedgerGate>(
            listener: (context, gate) {
              if (gate == LedgerGate.needsSetup) context.go('/ledger-setup');
            },
          ),
        ],
        // a big download covers the app until it ends, so no one acts on an old balance
        child: BlocBuilder<SyncCubit, SyncState>(
          bloc: _sync,
          buildWhen: (a, b) =>
              a.showsCatchUp != b.showsCatchUp ||
              (b.showsCatchUp &&
                  (a.catchUp != b.catchUp || a.phase != b.phase)),
          builder: (context, sync) => sync.showsCatchUp
              ? CatchUpView(state: sync)
              : BlocBuilder<ShopLayoutCubit, ShopLayout?>(
                  builder: (context, layout) {
                    // the photograph tab only where the operator switched it on
                    final photo = context.select<CashBookCubit, bool>(
                        (cubit) => cubit.state.captureEnabled);
                    final tabs = _tabs(layout, photo);
                    final at = tabs.indexOf(_selected ?? tabs.first);
                    final index = at < 0 ? 0 : at;
                    return Scaffold(
                      body: IndexedStack(
                        index: index,
                        children: [
                          for (final tab in tabs)
                            KeyedSubtree(
                                key: ValueKey(tab), child: _page(tab, tabs))
                        ],
                      ),
                      // the subscription's line sits above the menu, so every tab shows it
                      bottomNavigationBar: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CatchUpBanner(),
                          const SubscriptionBanner(),
                          NavigationBar(
                            selectedIndex: index,
                            onDestinationSelected: (i) =>
                                setState(() => _selected = tabs[i]),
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
      ),
    );
  }

  Widget _page(_Tab tab, List<_Tab> tabs) => switch (tab) {
        _Tab.debts => BlocProvider(
            create: (_) => getIt<CustomersListCubit>(),
            child: CustomersView(onReports: () {
              if (tabs.contains(_Tab.reports)) {
                setState(() => _selected = _Tab.reports);
              } else {
                context.push('/reportsPage');
              }
            }),
          ),
        _Tab.cash => const HomeView(),
        _Tab.capture => const CapturesView(),
        _Tab.reports => BlocProvider(
            create: (_) => getIt<ReportsCubit>(), child: const ReportsView()),
        _Tab.sales => const SalesView(),
        _Tab.stock => const StockView(),
        _Tab.more => const SettingsView(),
      };
}

/// A screen of the bottom menu.
enum _Tab { debts, cash, capture, reports, sales, stock, more }

/// The layout's tabs, with the photograph tab before the reports (or «more») when it is on.
List<_Tab> _tabs(ShopLayout? layout, bool photo) {
  final tabs = [..._layoutTabs(layout)];
  if (photo) {
    final reports = tabs.indexOf(_Tab.reports);
    tabs.insert(reports < 0 ? tabs.indexOf(_Tab.more) : reports, _Tab.capture);
  }
  return tabs;
}

/// The simple notebook keeps its menu; the extended one shows the shop first, in the layout the vendor chose (Z210).
List<_Tab> _layoutTabs(ShopLayout? layout) => switch (layout) {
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
      _Tab.capture => NavigationDestination(
          icon: const Icon(Icons.photo_camera_outlined),
          selectedIcon: const Icon(Icons.photo_camera),
          label: t.navPaperAi),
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
