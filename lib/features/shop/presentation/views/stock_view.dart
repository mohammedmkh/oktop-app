import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/presentation/cubit/shop_day_cubit.dart';
import 'package:oktop_app/features/shop/presentation/views/sales_view.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «المخزون» of the extended notebook (Z210): how many products, and what runs low. Products are added on the cashier.
class StockView extends StatelessWidget {
  const StockView({super.key});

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
                    SoftHeader(subtitle: info?.name, title: t.navStock),
              ),
            ),
            ShopDayBody(builder: (day, _) => _Stock(day: day)),
          ],
        ),
      ),
    );
  }
}

class _Stock extends StatelessWidget {
  const _Stock({required this.day});

  final ShopDay day;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        TintCard(
          color: AppColors.tintGreen,
          edge: AppColors.tintGreenEdge,
          child: Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: AppColors.brand),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(t.shopProducts,
                      style: const TextStyle(color: AppColors.ink2))),
              Text('${day.products}',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.shopLowStock,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              if (day.lowStock.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(t.shopNothingLow,
                      style: const TextStyle(color: AppColors.ink3)),
                ),
              for (final l in day.lowStock)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 18, color: AppColors.payable),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l.$1)),
                      Text(t.shopLeft(l.$2, l.$3),
                          style: const TextStyle(color: AppColors.expense)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Text(t.shopStockHint,
              style: const TextStyle(color: AppColors.ink3, fontSize: 12)),
        ),
      ],
    );
  }
}
