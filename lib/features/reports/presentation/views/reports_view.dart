import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/person_avatar.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The reports. First «where you stand now» (nothing to do with a period): the net, what customers owe, what is owed
/// to traders, the cash, the counters and the biggest debtors. Then «the period»: four figures against the period
/// before, the collection rate, one chart with three views, the busiest customers, and the summary on WhatsApp.
class ReportsView extends StatelessWidget {
  const ReportsView({super.key});

  static String _periodName(AppLocalizations t, ReportPeriod p) => switch (p) {
        ReportPeriod.today => t.quickToday,
        ReportPeriod.week => t.periodWeek,
        ReportPeriod.month => t.periodMonth,
        ReportPeriod.custom => t.periodCustom,
      };

  static String _vs(AppLocalizations t, ReportPeriod p) => switch (p) {
        ReportPeriod.today => t.reportVsYesterday,
        ReportPeriod.week => t.reportVsLastWeek,
        ReportPeriod.month => t.reportVsLastMonth,
        ReportPeriod.custom => t.reportVsBefore,
      };

  static String _text(AppLocalizations t, ReportsState s, String business) {
    final f = s.figures!;
    String m(int v) =>
        Money.show(v, exponent: f.exponent, currency: f.currency);
    return [
      '${t.navReports} · ${_periodName(t, s.period)}',
      if (business.isNotEmpty) business,
      '',
      '${t.reportNewDebts}: ${m(f.newDebts)}',
      '${t.reportRepayments}: ${m(f.repayments)}',
      '${s.personal ? t.reportBorrowedP : t.reportPurchases}: ${m(f.purchases)}',
      '${s.personal ? t.reportPaidBackP : t.reportTraderPayments}: ${m(f.traderPayments)}',
      '${t.reportIncome}: ${m(f.income)}',
      '${t.reportExpenses}: ${m(f.expenses)}',
    ].join('\n');
  }

  Future<void> _pickRange(BuildContext context) async {
    final cubit = context.read<ReportsCubit>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final range = await showDateRangePicker(
      context: context,
      firstDate:
          today.subtract(const Duration(days: ReportsCubit.windowDays - 1)),
      lastDate: today,
    );
    if (range != null)
      cubit.setPeriod(ReportPeriod.custom, from: range.start, to: range.end);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, s) {
        final cubit = context.read<ReportsCubit>();
        final info = context.watch<BusinessInfoCubit>().state;
        return Scaffold(
          backgroundColor: AppColors.paper,
          body: !s.loaded
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _Top(state: s, info: info)),
                    SliverToBoxAdapter(child: _Counters(state: s)),
                    if (s.overview!.top.isNotEmpty)
                      SliverToBoxAdapter(
                          child: _TopDebtors(
                              state: s, business: info?.name ?? '')),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                        child: Text(t.reportPeriodTitle,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    if (s.writtenOff > 0 || s.forgiven > 0)
                      SliverToBoxAdapter(child: _Closed(state: s)),
                    SliverToBoxAdapter(
                      child: _Periods(
                        selected: s.period,
                        onPick: (p) => p == ReportPeriod.custom
                            ? _pickRange(context)
                            : cubit.setPeriod(p),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                        child: Text(
                          '${t.reportRange(s.from, s.to)} · ${Money.symbol(s.currency ?? '')}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.ink3),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: _Tiles(state: s)),
                    if (s.figures!.collectionRate != null)
                      SliverToBoxAdapter(child: _Collection(state: s)),
                    SliverToBoxAdapter(child: _Chart(state: s)),
                    if (s.active.isNotEmpty)
                      SliverToBoxAdapter(child: _Active(state: s)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => context.push('/records'),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                            decoration: BoxDecoration(
                                color: AppColors.paperField,
                                border: Border.all(color: AppColors.paperLine),
                                borderRadius: BorderRadius.circular(22)),
                            child: Row(
                              children: [
                                const Icon(Icons.search, color: AppColors.ink3),
                                const SizedBox(width: 8),
                                Text(t.reportSearch(s.count),
                                    style:
                                        const TextStyle(color: AppColors.ink3)),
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
                              backgroundColor: AppColors.deep,
                              shape: const StadiumBorder(),
                              minimumSize: const Size.fromHeight(46),
                              textStyle: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700)),
                          onPressed: () =>
                              OpenLink.whatsapp(_text(t, s, info?.name ?? '')),
                          icon: const Icon(Icons.chat_outlined, size: 18),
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

/// The green top with the currency switch, and the card on it: the net, what customers owe, what traders are owed, cash.
class _Top extends StatelessWidget {
  const _Top({required this.state, required this.info});

  final ReportsState state;
  final BusinessInfo? info;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = state.overview!;
    String m(int v) =>
        Money.show(v, exponent: o.exponent, currency: o.currency, whole: true);
    final net = o.customersOwe - o.owedToTraders;
    Widget box(String label, String value, String sub, Color bg, Color edge,
            Color fg) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
                color: AppColors.paperCard,
                border: Border.all(color: AppColors.paperLine),
                borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(fontSize: 11.5, color: AppColors.ink3)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: fg)),
                ),
                Text(sub,
                    style:
                        const TextStyle(fontSize: 11, color: AppColors.ink3)),
              ],
            ),
          ),
        );
    return Column(
      children: [
        SoftHeader(
          subtitle: info?.name,
          title: t.navReports,
          trailing: state.currencies.length > 1
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: _CurrencySwitch(state: state))
              : null,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(18, 13, 18, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.heroStart, AppColors.heroEnd]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: AppColors.heroEnd.withValues(alpha: .24),
                  blurRadius: 24,
                  offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.reportNet,
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(m(net),
                    style: TextStyle(
                        fontSize: 36,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color:
                            net >= 0 ? AppColors.gold : AppColors.onHeroLate)),
              ),
              Text(state.personal ? t.reportNetHintP : t.reportNetHint,
                  style: const TextStyle(
                      fontSize: 11.5, color: Colors.white60, height: 1.5)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  box(
                      state.personal
                          ? t.reportPeopleOweYouP
                          : t.reportCustomersOweYou,
                      m(o.customersOwe),
                      state.personal
                          ? t.reportAtPeopleP(o.owedByCount)
                          : t.reportAtCustomers(o.owedByCount),
                      AppColors.tintRed,
                      AppColors.tintRedEdge,
                      AppColors.expense),
                  const SizedBox(width: 10),
                  box(
                      state.personal
                          ? t.reportYouOwePeopleP
                          : t.reportYouOweTraders,
                      m(o.owedToTraders),
                      state.personal
                          ? t.reportToPeopleP(o.traderCount)
                          : t.reportToTraders(o.traderCount),
                      AppColors.tintAmber,
                      AppColors.tintAmberEdge,
                      AppColors.payable),
                ],
              ),
              if (o.cash != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    box(
                        t.reportCashNow,
                        m(o.cash!),
                        t.reportCashFrom,
                        AppColors.tintGreen,
                        AppColors.tintGreenEdge,
                        AppColors.income),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrencySwitch extends StatelessWidget {
  const _CurrencySwitch({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReportsCubit>();
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: AppColors.paperField, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in state.currencies)
            GestureDetector(
              onTap: () => cubit.setCurrency(c),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                decoration: BoxDecoration(
                    color: c == state.currency
                        ? AppColors.paperCard
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(Money.symbol(c),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: c == state.currency
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: c == state.currency
                            ? AppColors.deep
                            : AppColors.ink2)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Counters extends StatelessWidget {
  const _Counters({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = state.overview!;
    Widget st(int v, String label, {bool warn = false}) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
                color: AppColors.paperCard,
                border: Border.all(color: AppColors.paperLine),
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text('$v',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color:
                            warn && v > 0 ? AppColors.expense : AppColors.ink)),
                const SizedBox(height: 1),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 10.5, color: AppColors.ink2, height: 1.35)),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        children: [
          st(
              state.personal
                  ? state.customerCount + state.traderCount
                  : state.customerCount,
              state.personal ? t.statPeopleP : t.statCustomers),
          const SizedBox(width: 6),
          st(o.owingCount, t.statOwing),
          const SizedBox(width: 6),
          st(o.lateCount, t.statLate, warn: true),
          if (!state.personal) ...[
            const SizedBox(width: 6),
            st(state.traderCount, t.statTraders),
          ],
        ],
      ),
    );
  }
}

class _TopDebtors extends StatelessWidget {
  const _TopDebtors({required this.state, required this.business});

  final ReportsState state;
  final String business;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = state.overview!;
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Text(t.reportTopDebtors,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        _PaperCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              for (final c in o.top)
                _DebtorRow(
                    person: c,
                    currency: o.currency,
                    late: CustomersListState.isLate(c, now),
                    business: business),
            ],
          ),
        ),
      ],
    );
  }
}

class _DebtorRow extends StatelessWidget {
  const _DebtorRow(
      {required this.person,
      required this.currency,
      required this.late,
      required this.business});

  final CustomerItem person;
  final String currency;
  final bool late;
  final String business;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final owed = person.owed.firstWhere((b) => b.currency == currency);
    final last = DateTime.tryParse(person.lastEntryAt ?? '')?.toLocal();
    final days = last == null ? null : DateTime.now().difference(last).inDays;
    final amounts = [
      for (final b in person.owed)
        Money.show(b.amount, exponent: b.exponent, currency: b.currency)
    ].join(' + ');
    return InkWell(
      onTap: () => context.push('/customers/${person.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            PersonAvatar(name: person.name, size: 36, solid: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(person.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                      if (late && days != null)
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: AppColors.expenseSoft,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(t.lateDays(days),
                              style: const TextStyle(
                                  fontSize: 10.5, color: AppColors.expense)),
                        ),
                    ],
                  ),
                  Text(
                      last == null
                          ? t.reportNoMove
                          : t.reportLastMove('${last.day}/${last.month}'),
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.ink3)),
                ],
              ),
            ),
            Text(
                Money.show(owed.amount,
                    exponent: owed.exponent, currency: currency, whole: true),
                style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.expense)),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => OpenLink.whatsapp(
                  t.reminderMessage(person.name, business, amounts),
                  phone: person.phone),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: AppColors.whatsappSoft,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.chat_rounded,
                    size: 17, color: AppColors.whatsapp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What deleting accounts in the period lost or kept: totals only, no names.
class _Closed extends StatelessWidget {
  const _Closed({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final o = state.overview!;
    Widget line(String label, int v, Color color) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.ink2))),
              Text(Money.show(v, exponent: o.exponent, currency: o.currency),
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        );
    return Column(children: [
      if (state.writtenOff > 0)
        line(t.reportWrittenOff, state.writtenOff, AppColors.expense),
      if (state.forgiven > 0)
        line(t.reportForgiven, state.forgiven, AppColors.income),
    ]);
  }
}

class _Periods extends StatelessWidget {
  const _Periods({required this.selected, required this.onPick});

  final ReportPeriod selected;
  final void Function(ReportPeriod) onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final p in ReportPeriod.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: GestureDetector(
                onTap: () => onPick(p),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color:
                          p == selected ? AppColors.deep : Colors.transparent,
                      borderRadius: BorderRadius.circular(17)),
                  child: Text(ReportsView._periodName(t, p),
                      maxLines: 1,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              p == selected ? FontWeight.w600 : FontWeight.w500,
                          color:
                              p == selected ? Colors.white : AppColors.ink3)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = state.figures!;
    final p = state.previous;
    final vs = ReportsView._vs(t, state.period);
    String m(int v) =>
        Money.show(v, exponent: f.exponent, currency: f.currency, whole: true);
    // «upIsBad»: more new debts or more purchases is the red direction, more repayments the green one
    Widget tile(String label, int now, int? before, Color color,
        {required bool upIsBad}) {
      Widget? delta;
      if (before != null && before > 0) {
        final pct = ((now - before) * 100 / before).round();
        final text = pct == 0
            ? t.reportSame(vs)
            : (pct > 0 ? t.reportUp(pct, vs) : t.reportDown(-pct, vs));
        final c = pct == 0
            ? AppColors.ink3
            : ((pct > 0) == upIsBad ? AppColors.expense : AppColors.income);
        delta = Text(text, style: TextStyle(fontSize: 11, color: c));
      }
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
            color: AppColors.paperCard,
            border: Border.all(color: AppColors.paperLine),
            borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.ink3))),
              ],
            ),
            const SizedBox(height: 2),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(m(now),
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: color))),
            if (delta != null) ...[const SizedBox(height: 2), delta],
          ],
        ),
      );
    }

    final tiles = [
      tile(t.reportNewDebts, f.newDebts, p?.newDebts, AppColors.expense,
          upIsBad: true),
      tile(t.reportRepayments, f.repayments, p?.repayments, AppColors.income,
          upIsBad: false),
      tile(state.personal ? t.reportBorrowedP : t.reportPurchases, f.purchases,
          p?.purchases, AppColors.payable,
          upIsBad: true),
      tile(state.personal ? t.reportPaidBackP : t.reportTraderPayments,
          f.traderPayments, p?.traderPayments, AppColors.ink2,
          upIsBad: false),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(children: [
            Expanded(child: tiles[0]),
            const SizedBox(width: 8),
            Expanded(child: tiles[1])
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: tiles[2]),
            const SizedBox(width: 8),
            Expanded(child: tiles[3])
          ]),
        ],
      ),
    );
  }
}

class _Collection extends StatelessWidget {
  const _Collection({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = state.figures!;
    final rate = f.collectionRate!;
    final before = state.previous?.collectionRate;
    // «out of every 100 of new debt, this much came back», in whole units of the currency
    final per100 = Money.show(rate, exponent: 0, currency: f.currency);
    return _PaperCard(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Row(
        children: [
          SizedBox(
            width: 66,
            height: 66,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 66,
                  height: 66,
                  child: CircularProgressIndicator(
                    value: (rate.clamp(0, 100)) / 100,
                    strokeWidth: 8,
                    backgroundColor: AppColors.paperLine,
                    color: AppColors.income,
                  ),
                ),
                Text('$rate%',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.income)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.reportCollect,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  t.reportCollectText(per100),
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.ink2, height: 1.6),
                ),
                if (before != null)
                  Text(t.reportCollectPrev(before),
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.ink3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two bars a day for the last seven days; what they are comes from the three choices above them.
class _Chart extends StatelessWidget {
  const _Chart({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<ReportsCubit>();
    final kind = state.chartKind;
    final (c1, c2, l1, l2) = switch (kind) {
      ChartKind.customers => (
          AppColors.expense,
          AppColors.income,
          t.reportNewDebts,
          t.reportRepayments
        ),
      ChartKind.traders => (
          AppColors.payable,
          AppColors.ink2,
          state.personal ? t.reportBorrowedP : t.reportPurchases,
          state.personal ? t.reportPaidBackP : t.reportTraderPayments
        ),
      ChartKind.cash => (
          AppColors.income,
          AppColors.expense,
          t.reportIncome,
          t.reportExpenses
        ),
    };
    var top = 1;
    for (final d in state.chart) {
      final (a, b) = d.of(kind);
      if (a > top) top = a;
      if (b > top) top = b;
    }
    Widget bar(int v, Color c) => Container(
          width: 9,
          height: 3 + 98 * v / top,
          // the bars a shade softer on the paper
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
              color: c.withValues(alpha: .8),
              borderRadius: BorderRadius.circular(5)),
        );
    Widget legend(Color c, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: c, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 4),
            Text(text,
                style: const TextStyle(fontSize: 11, color: AppColors.ink2)),
          ],
        );
    final names = {
      ChartKind.customers: state.personal ? t.chartOwedToMeP : t.chartCustomers,
      ChartKind.traders: state.personal ? t.chartIOweP : t.chartTraders,
      ChartKind.cash: t.chartCash,
    };
    return _PaperCard(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(
                      state.personal
                          ? t.reportDebtsAndRepaymentsP
                          : t.reportDebtsAndRepayments,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700))),
              legend(c1, l1),
              const SizedBox(width: 10),
              legend(c2, l2),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final k in ChartKind.values)
                GestureDetector(
                  onTap: () => cubit.setChartKind(k),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: k == kind
                            ? AppColors.deepSoft
                            : AppColors.paperField,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(names[k]!,
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                k == kind ? FontWeight.w600 : FontWeight.w400,
                            color:
                                k == kind ? AppColors.deep : AppColors.ink2)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 104,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final d in state.chart)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        bar(d.of(kind).$1, c1),
                        bar(d.of(kind).$2, c2)
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 8, color: AppColors.paperLine),
          Row(
            children: [
              for (var i = 0; i < state.chart.length; i++)
                Expanded(
                  child: Text(
                    i == state.chart.length - 1
                        ? t.quickToday
                        : _short(state.chart[i].day),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: i == state.chart.length - 1
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: i == state.chart.length - 1
                            ? AppColors.deep
                            : AppColors.ink3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _short(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? '' : '${d.day}/${d.month}';
  }
}

class _Active extends StatelessWidget {
  const _Active({required this.state});

  final ReportsState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = state.figures!;
    String m(int v) =>
        Money.show(v, exponent: f.exponent, currency: f.currency, whole: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Text(state.personal ? t.reportMostActiveP : t.reportMostActive,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        _PaperCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              for (final a in state.active)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      PersonAvatar(name: a.name, size: 36, solid: true),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                            Text(
                                t.reportActiveLine(
                                    a.moves, m(a.took), m(a.paid)),
                                style: const TextStyle(
                                    fontSize: 11.5, color: AppColors.ink3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A warm card with a thin edge, the paper look of the reports.
class _PaperCard extends StatelessWidget {
  const _PaperCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
            color: AppColors.paperCard,
            border: Border.all(color: AppColors.paperLine),
            borderRadius: BorderRadius.circular(18)),
        child: child,
      );
}
