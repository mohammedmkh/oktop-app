import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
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
                child: TintCard(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  color: AppColors.tintGreen,
                  edge: AppColors.tintGreenEdge,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(t.cashInBox,
                              style: const TextStyle(
                                  color: AppColors.ink2, fontSize: 13)),
                          const Spacer(),
                          if ((state.figures?.length ?? 0) > 1)
                            for (final x in state.figures!)
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(start: 6),
                                child: GestureDetector(
                                  onTap: () => context
                                      .read<CashBookCubit>()
                                      .select(x.currency),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: x.currency == f.currency
                                          ? AppColors.ink
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(x.currency,
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: x.currency == f.currency
                                                ? Colors.white
                                                : AppColors.ink2)),
                                  ),
                                ),
                              ),
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          Money.show(f.balance,
                              exponent: f.exponent, currency: f.currency),
                          style: const TextStyle(
                              fontSize: 36,
                              height: 1.3,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TodayTile(
                            label: t.cashInToday,
                            value:
                                '+${Money.format(inToday, exponent: f.exponent)}',
                            color: AppColors.income,
                            background: AppColors.tintGreen,
                            edge: AppColors.tintGreenEdge),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TodayTile(
                            label: t.cashOutToday,
                            value:
                                '−${Money.format(outToday, exponent: f.exponent)}',
                            color: AppColors.expense,
                            background: AppColors.tintRed,
                            edge: AppColors.tintRedEdge),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _BigAction(
                          label: t.cashAddIncome,
                          icon: Icons.add,
                          color: AppColors.income,
                          background: AppColors.incomeSoft,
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
                          background: AppColors.expenseSoft,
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
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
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
    String? day;
    for (final e in entries) {
      if (e.businessDate != day) {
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
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 2),
          child: Text(
              '$title · ${t.dayNet} ${net >= 0 ? '+' : '−'}${Money.show(net.abs(), exponent: e.exponent, currency: e.currency)}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink3)),
        ));
      }
      out.add(_EntryTile(entry: e, out: isOut(e, traders)));
    }
    return out;
  }
}

class _TodayTile extends StatelessWidget {
  const _TodayTile(
      {required this.label,
      required this.value,
      required this.color,
      required this.background,
      required this.edge});

  final String label;
  final String value;
  final Color color;
  final Color background;
  final Color edge;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
            color: background,
            border: Border.all(color: edge),
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
            Text(value,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      );
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: background,
        shape: StadiumBorder(
            side: BorderSide(color: color.withValues(alpha: .25))),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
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
    return Container(
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/entries/${entry.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle),
                  child: Icon(out ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color, size: 19),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w600)),
                      if (sub.isNotEmpty)
                        Text(sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.ink3)),
                    ],
                  ),
                ),
                Text(
                  '${out ? '−' : '+'}${Money.format(entry.amount, exponent: entry.exponent)}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      color: color, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
