import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/features/sync/presentation/cubit/personal_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The cash book: what is in the box now (big, on the green), today's in and out, two big buttons, and the entries by
/// day; a customer's repayment and a payment to a trader land here by themselves.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Is this entry money out of the box?
  static bool isOut(EntryItem e, Set<String> traders) =>
      e.entryKind == 'expense' ||
      (e.entryKind == 'repayment' && traders.contains(e.contactId));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CashBookCubit, CashBookState>(
      builder: (context, state) {
        if (!state.loaded) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final f = state.current ??
            const CashFigure(
                currency: '', exponent: 2, balance: 0, income: 0, expense: 0);
        final recent = state.recentOfCurrent;
        final today = _iso(DateTime.now());
        var inToday = 0;
        var outToday = 0;
        for (final e in recent.where((e) => e.businessDate == today)) {
          if (isOut(e, state.traderIds)) {
            outToday += e.amount;
          } else {
            inToday += e.amount;
          }
        }
        return Scaffold(
          backgroundColor: AppColors.paper,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
                  builder: (context, info) => SoftHeader(
                    subtitle: info?.name,
                    title: t.navCash,
                    trailing: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NotificationBell(color: AppColors.ink2),
                        SyncStatusChip(compact: true),
                        SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _CashCard(
                  figure: f,
                  figures: state.figures ?? const [],
                  inToday: inToday,
                  outToday: outToday,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _BigAction(
                          label: t.cashAddIncome,
                          icon: Icons.add,
                          color: AppColors.deep,
                          onTap: () =>
                              context.push('/entries/new?kind=payment'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BigAction(
                          label: t.cashAddExpense,
                          icon: Icons.remove,
                          color: AppColors.expense,
                          onTap: () =>
                              context.push('/entries/new?kind=expense'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (recent.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(t.cashRecentEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.ink2)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.list(
                      children: _byDay(context, t, recent, state.traderIds)),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _byDay(BuildContext context, AppLocalizations t,
      List<EntryItem> entries, Set<String> traders) {
    final out = <Widget>[];
    final now = DateTime.now();
    final today = _iso(now);
    final yesterday = _iso(now.subtract(const Duration(days: 1)));
    var group = <Widget>[];
    void closeDay() {
      if (group.isEmpty) return;
      out.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: AppColors.paperCard,
            border: Border.all(color: AppColors.paperLine),
            borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          for (var i = 0; i < group.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.paperLine),
            group[i],
          ],
        ]),
      ));
      group = [];
    }

    String? day;
    for (final e in entries) {
      if (e.businessDate != day) {
        closeDay();
        day = e.businessDate;
        var net = 0;
        for (final x in entries.where((x) => x.businessDate == day)) {
          net += isOut(x, traders) ? -x.amount : x.amount;
        }
        final title = day == today
            ? t.quickToday
            : day == yesterday
                ? t.yesterday
                : day;
        out.add(Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 5),
          child: Text(
              '$title · ${t.dayNet} ${net >= 0 ? '+' : '−'}${Money.show(net.abs(), exponent: e.exponent, currency: e.currency)}',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink3)),
        ));
      }
      group.add(_EntryTile(entry: e, out: isOut(e, traders)));
    }
    closeDay();
    return out;
  }
}

/// The dark card: what is in the box in gold, the currencies to switch between, and today's in and out.
class _CashCard extends StatelessWidget {
  const _CashCard(
      {required this.figure,
      required this.figures,
      required this.inToday,
      required this.outToday});

  final CashFigure figure;
  final List<CashFigure> figures;
  final int inToday;
  final int outToday;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final f = figure;
    String show(int v) =>
        Money.show(v, exponent: f.exponent, currency: f.currency, whole: true);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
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
          Row(
            children: [
              Text(t.cashInBox,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              if (figures.length > 1)
                for (final x in figures)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: GestureDetector(
                      onTap: () =>
                          context.read<CashBookCubit>().select(x.currency),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: x.currency == f.currency
                              ? AppColors.gold
                              : Colors.white.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(x.currency,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: x.currency == f.currency
                                    ? AppColors.heroEnd
                                    : Colors.white70)),
                      ),
                    ),
                  ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              Money.show(f.balance, exponent: f.exponent, currency: f.currency),
              style: const TextStyle(
                  fontSize: 36,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text('${t.cashInToday} ${show(inToday)}',
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onHeroIncome)),
              ),
              Flexible(
                child: Text('${t.cashOutToday} ${show(outToday)}',
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onHeroLate)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One of the two buttons under the card: a full pill with white words.
class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 19),
                const SizedBox(width: 7),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.out});

  final EntryItem entry;
  final bool out;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final color = out ? AppColors.expense : AppColors.income;
    final what = switch (entry.entryKind) {
      'repayment' => out
          ? (context.read<PersonalCubit>().state
              ? t.cashPersonPaymentP
              : t.cashTraderPayment)
          : t.cashCustomerRepayment,
      'expense' => t.entryKindExpense,
      _ => t.entryKindIncome,
    };
    final title = entry.name.isNotEmpty
        ? '$what · ${entry.name}'
        : (entry.note.isNotEmpty ? entry.note : what);
    final d = DateTime.tryParse(entry.recordedAt)?.toLocal();
    final sub = [
      if (entry.refused) t.entryRefused,
      if (d != null)
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}',
      if (entry.name.isNotEmpty && entry.note.isNotEmpty) entry.note,
      if (entry.entryKind == 'repayment') t.fromDebtsBook,
    ].join(' · ');
    return InkWell(
      onTap: () => context.push('/entries/${entry.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(
                  out
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                  size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w600)),
                  if (sub.isNotEmpty)
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.ink3)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              Money.show(entry.amount,
                  exponent: entry.exponent, currency: entry.currency),
              style: TextStyle(
                  color: out ? AppColors.ink : AppColors.income,
                  fontSize: 15,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
