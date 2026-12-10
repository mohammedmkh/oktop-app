import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/brand_header.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The reports: a period, the figures that matter (new debts, repayments, purchases, payments to traders, income,
/// expenses), the customers' debts and repayments of the last six days, a search over the entries, and the summary
/// sent on WhatsApp.
class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  static String _text(AppLocalizations t, ReportsState s, String business) {
    final lines = <String>[
      '${t.navReports} · ${_periodName(t, s.period)}',
      if (business.isNotEmpty) business,
    ];
    for (final f in s.figures ?? const <ReportFigures>[]) {
      String m(int v) =>
          Money.show(v, exponent: f.exponent, currency: f.currency);
      lines.addAll([
        '',
        '${t.reportNewDebts}: ${m(f.newDebts)}',
        '${t.reportRepayments}: ${m(f.repayments)}',
        '${t.reportPurchases}: ${m(f.purchases)}',
        '${t.reportTraderPayments}: ${m(f.traderPayments)}',
        '${t.reportIncome}: ${m(f.income)}',
        '${t.reportExpenses}: ${m(f.expenses)}',
      ]);
    }
    return lines.join('\n');
  }

  static String _periodName(AppLocalizations t, ReportPeriod p) => switch (p) {
        ReportPeriod.today => t.quickToday,
        ReportPeriod.week => t.periodWeek,
        ReportPeriod.month => t.periodMonth,
        ReportPeriod.quarter => t.periodQuarter,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, s) {
        final cubit = context.read<ReportsCubit>();
        final figures = s.figures;
        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
                  builder: (context, info) =>
                      BrandHeader(subtitle: info?.name, title: t.navReports),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Row(
                    children: [
                      for (final p in ReportPeriod.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                            label: Text(_periodName(t, p)),
                            selected: s.period == p,
                            onSelected: (_) => cubit.setPeriod(p),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (figures == null)
                const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()))
              else if (figures.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(t.reportEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.ink2)),
                  ),
                )
              else
                for (final f in figures) ...[
                  SliverToBoxAdapter(child: _Kpis(f: f)),
                  SliverToBoxAdapter(child: _Bars(f: f)),
                ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.push('/records'),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.line),
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: AppColors.ink3),
                          const SizedBox(width: 8),
                          Text(t.reportSearch(s.count),
                              style: const TextStyle(color: AppColors.ink3)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366)),
                    onPressed: figures == null || figures.isEmpty
                        ? null
                        : () => OpenLink.whatsapp(_text(
                            t,
                            s,
                            context.read<BusinessInfoCubit>().state?.name ??
                                '')),
                    icon: const Icon(Icons.send),
                    label: Text(t.reportSendWhatsapp),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.f});

  final ReportFigures f;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    String m(int v) =>
        Money.show(v, exponent: f.exponent, currency: f.currency, whole: true);
    final tiles = [
      (t.reportNewDebts, m(f.newDebts), AppColors.expense),
      (t.reportRepayments, m(f.repayments), AppColors.income),
      (t.reportIncome, m(f.income), AppColors.income),
      (t.reportExpenses, m(f.expenses), AppColors.expense),
      (t.reportPurchases, m(f.purchases), AppColors.payable),
      (t.reportTraderPayments, m(f.traderPayments), AppColors.expense),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.4,
        children: [
          for (final (label, value, color) in tiles)
            SoftCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.ink2)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: color)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The customers' debts (red) and repayments (green) of the last six days, side by side.
class _Bars extends StatelessWidget {
  const _Bars({required this.f});

  final ReportFigures f;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final days = f.days.entries.toList();
    var top = 1;
    for (final d in days) {
      if (d.value.$1 > top) top = d.value.$1;
      if (d.value.$2 > top) top = d.value.$2;
    }
    final names = [
      t.daySat,
      t.daySun,
      t.dayMon,
      t.dayTue,
      t.dayWed,
      t.dayThu,
      t.dayFri,
    ];
    String weekday(String iso) {
      final d = DateTime.tryParse(iso);
      return d == null ? '' : names[(d.weekday + 1) % 7];
    }

    Widget bar(int v, Color c) => Expanded(
          child: Container(
            height: 4 + 92 * v / top,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
                color: c,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(5))),
          ),
        );
    return SoftCard(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.reportDebtsAndRepayments,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              _Legend(color: AppColors.expense, text: t.reportNewDebts),
              const SizedBox(width: 10),
              _Legend(color: AppColors.income, text: t.reportRepayments),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final d in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          bar(d.value.$1, AppColors.expense),
                          bar(d.value.$2, AppColors.income),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Text(weekday(d.key),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 10.5, color: AppColors.ink3)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(fontSize: 11, color: AppColors.ink2)),
        ],
      );
}
