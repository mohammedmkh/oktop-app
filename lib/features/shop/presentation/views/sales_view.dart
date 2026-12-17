import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_cubit.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «المبيعات» of the extended notebook (Z210): the shop's day from its books, read online.
class SalesView extends StatelessWidget {
  const SalesView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<ShopDayCubit>().load(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
                builder: (context, info) =>
                    SoftHeader(subtitle: info?.name, title: t.navSales),
              ),
            ),
            ShopDayBody(
                builder: (day, currency) =>
                    _Sales(day: day, currency: currency)),
          ],
        ),
      ),
    );
  }
}

/// The three states of a screen that reads the shop's day: waiting, needs the internet (with a retry), or the day.
class ShopDayBody extends StatelessWidget {
  const ShopDayBody({super.key, required this.builder});

  final Widget Function(ShopDay day, String currency) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final currency =
        context.watch<BusinessInfoCubit>().state?.currency ?? 'ILS';
    return BlocBuilder<ShopDayCubit, ShopDayState>(
      builder: (context, s) => switch (s) {
        ShopDaySuccessState(:final day) =>
          SliverToBoxAdapter(child: builder(day, currency)),
        ShopDayFailureState() => SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded,
                      size: 40, color: AppColors.ink3),
                  const SizedBox(height: 12),
                  Text(t.shopNeedsInternet,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.ink2)),
                  const SizedBox(height: 12),
                  OutlinedButton(
                      onPressed: () => context.read<ShopDayCubit>().load(),
                      child: Text(t.shopRetry)),
                ],
              ),
            ),
          ),
        _ => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator())),
      },
    );
  }
}

/// Minor units as the business shows them (the dinar has three decimals).
String shopMoney(int minor, String currency) =>
    '${Money.format(minor, exponent: currency == 'JOD' ? 3 : 2)} $currency';

class _Sales extends StatelessWidget {
  const _Sales({required this.day, required this.currency});

  final ShopDay day;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final max = day.week.fold<int>(1, (m, d) => d.$2 > m ? d.$2 : m);
    final change = day.salesChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        TintCard(
          color: AppColors.tintGreen,
          edge: AppColors.tintGreenEdge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.shopTodaySales,
                  style: const TextStyle(color: AppColors.ink2)),
              const SizedBox(height: 4),
              Text(shopMoney(day.todaySales, currency),
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.income)),
              const SizedBox(height: 6),
              Text(t.shopOrders(day.todayOrders),
                  style: const TextStyle(color: AppColors.ink2)),
              if (change != null)
                Text(t.shopVsYesterday(change),
                    style: TextStyle(
                        color: change >= 0
                            ? AppColors.income
                            : AppColors.expense)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: AppColors.brand),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(t.shopProfitToday,
                      style: const TextStyle(color: AppColors.ink2))),
              Text(
                  day.profitToday == null
                      ? t.shopProfitUnknown
                      : shopMoney(day.profitToday!, currency),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.shopWeek,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              SizedBox(
                height: 90,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final d in day.week)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: 4 + 66 * d.$2 / max,
                                decoration: BoxDecoration(
                                    color: AppColors.brand,
                                    borderRadius: BorderRadius.circular(4)),
                              ),
                              const SizedBox(height: 4),
                              Text(d.$1.substring(8),
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.ink3)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.shopTopProducts,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              if (day.topProducts.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(t.shopNoSales,
                      style: const TextStyle(color: AppColors.ink3)),
                ),
              for (final p in day.topProducts)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(p.$1)),
                      Text(shopMoney(p.$2, currency),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
