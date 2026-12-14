import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:oktop_app/features/customers/presentation/views/person_picker_sheet.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/brand_header.dart';
import 'package:oktop_app/core/widgets/person_avatar.dart';
import 'package:oktop_app/core/widgets/round_action.dart';
import 'package:oktop_app/core/widgets/soft_card.dart';
import 'package:oktop_app/core/widgets/total_tile.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/widgets/debt_limit_strip.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The debts book: the customers (what they owe the vendor) or the traders (what the vendor owes them), a summary card
/// on the green, the shortcuts, a search and a filter, and the list with each one's balance.
class CustomersView extends StatelessWidget {
  const CustomersView({super.key, this.onReports});

  /// Opens the reports tab.
  final VoidCallback? onReports;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CustomersListCubit, CustomersListState>(
      builder: (context, state) {
        final cubit = context.read<CustomersListCubit>();
        final visible = state.visible;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.brand,
            foregroundColor: Colors.white,
            onPressed: () => context.push('/customers/new?kind=${state.kind}'),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(state.traders ? t.addTrader : t.addCustomerShort,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
                      builder: (context, info) => BrandHeader(
                        subtitle: info?.name,
                        title: t.navDebts,
                        trailing: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [NotificationBell(), SyncStatusChip()],
                        ),
                        overlap: 64,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.paddingOf(context).top + 74),
                      child: _Summary(state: state, onReports: onReports),
                    ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                  child: TextField(
                    onChanged: cubit.setSearch,
                    decoration: InputDecoration(
                      hintText:
                          state.traders ? t.searchTraders : t.searchCustomers,
                      prefixIcon:
                          const Icon(Icons.search, color: AppColors.ink3),
                      suffixIcon: PopupMenuButton<PeopleSort>(
                        tooltip: t.sortPeople,
                        icon:
                            const Icon(Icons.swap_vert, color: AppColors.brand),
                        initialValue: state.sort,
                        onSelected: cubit.setSort,
                        itemBuilder: (_) => [
                          for (final s in PeopleSort.values)
                            CheckedPopupMenuItem(
                              value: s,
                              checked: state.sort == s,
                              child: Text(s == PeopleSort.newest
                                  ? t.sortNewest
                                  : t.sortLastMove),
                            ),
                        ],
                      ),
                      isDense: true,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      for (final f in PeopleFilter.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                            label: Text(switch (f) {
                              PeopleFilter.all => t.filterAll,
                              PeopleFilter.owing =>
                                state.traders ? t.filterWeOwe : t.filterOwing,
                              PeopleFilter.late => t.filterLate,
                              PeopleFilter.settled => t.filterSettled,
                            }),
                            selected: state.filter == f,
                            onSelected: (_) => cubit.setFilter(f),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (visible == null)
                const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()))
              else if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                        state.traders ? t.tradersEmpty : t.customersEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.ink2)),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: SoftCard(
                    padding: EdgeInsets.zero,
                    margin: const EdgeInsets.fromLTRB(14, 8, 14, 96),
                    child: Column(
                      children: [
                        for (var i = 0; i < visible.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppColors.line),
                          _PersonRow(person: visible[i]),
                        ],
                      ],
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

/// The card on the green: customers | traders, the two totals, the shortcuts.
class _Summary extends StatelessWidget {
  const _Summary({required this.state, this.onReports});

  final CustomersListState state;
  final VoidCallback? onReports;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<CustomersListCubit>();
    final owed = state.owedTotal;
    final moved = state.movedThisMonth.entries.toList();
    String show(CurrencyAmount a) => Money.show(a.amount,
        exponent: a.exponent, currency: a.currency, whole: true);
    final exponents = {for (final a in owed) a.currency: a.exponent};
    String showMoved(MapEntry<String, int> m) => Money.show(m.value,
        exponent: exponents[m.key] ?? 2, currency: m.key, whole: true);
    return SoftCard(
      raised: true,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                for (final k in const ['customer', 'trader'])
                  Expanded(
                    child: GestureDetector(
                      onTap: () => cubit.setKind(k),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: state.kind == k ? Colors.white : null,
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: state.kind == k
                              ? const [
                                  BoxShadow(
                                      color: Color(0x14000000), blurRadius: 4)
                                ]
                              : null,
                        ),
                        child: Text(
                          k == 'trader' ? t.tabTraders : t.tabCustomers,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: state.kind == k
                                  ? AppColors.brand
                                  : AppColors.ink2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TotalTile(
                  label: state.traders ? t.totalWeOwe : t.totalOwedToYou,
                  value: owed.isEmpty ? '0' : show(owed.first),
                  more: [for (final a in owed.skip(1)) show(a)],
                  color: state.traders ? AppColors.payable : AppColors.expense,
                  background: state.traders
                      ? AppColors.payableSoft
                      : AppColors.expenseSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TotalTile(
                  label:
                      state.traders ? t.totalPaidMonth : t.totalReceivedMonth,
                  value: moved.isEmpty ? '0' : showMoved(moved.first),
                  more: [for (final m in moved.skip(1)) showMoved(m)],
                  color: AppColors.income,
                  background: AppColors.incomeSoft,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.line),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (!state.traders)
                RoundAction(
                  icon: Icons.event_note_rounded,
                  label: t.actionCollect,
                  badge: state.lateCount,
                  onTap: () => context.push('/reminders'),
                ),
              RoundAction(
                icon: Icons.bar_chart_rounded,
                label: t.navReports,
                onTap: onReports,
              ),
              RoundAction(
                icon: Icons.history_rounded,
                label: t.settingsRecords,
                onTap: () => context.push('/records'),
              ),
              RoundAction(
                icon: Icons.add_rounded,
                label: state.traders ? t.quickPurchase : t.quickDebt,
                // asks who first: a debt is always on someone
                onTap: () => PersonPickerSheet.show(context,
                    people: state.people ?? const [], traders: state.traders),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person});

  final CustomerItem person;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final late = CustomersListState.isLate(person, DateTime.now());
    final last = DateTime.tryParse(person.lastEntryAt ?? '')?.toLocal();
    return InkWell(
      onTap: () => context.push('/customers/${person.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            PersonAvatar(name: person.name, size: 42),
            const SizedBox(width: 11),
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
                                fontSize: 15.5, fontWeight: FontWeight.w600)),
                      ),
                      if (person.limitLevel == DebtLimitLevel.reached) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: AppColors.expenseSoft,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(t.debtLimitBadge,
                              style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.expense)),
                        ),
                      ] else if (person.limitLevel == DebtLimitLevel.near) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: AppColors.payableSoft,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text('${person.limitPercent}%',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.payable)),
                        ),
                      ],
                      if (late && last != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(
                              t.lateDays(
                                  DateTime.now().difference(last).inDays),
                              style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF9A6400))),
                        ),
                      ],
                    ],
                  ),
                  Text(
                      last == null
                          ? t.noMovesYet
                          : '${t.lastMove}: ${_when(t, last)}',
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.ink3)),
                  // close to this month's debt limit, or at it: a thin bar, nothing at all before 80%
                  if (person.limitLevel == DebtLimitLevel.near ||
                      person.limitLevel == DebtLimitLevel.reached)
                    Padding(
                      padding: const EdgeInsets.only(top: 5, left: 18),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: person.limitUsed,
                          minHeight: 3,
                          color: debtLimitColors(person.limitLevel).bar,
                          backgroundColor: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            StandingText(customer: person),
          ],
        ),
      ),
    );
  }

  static String _when(AppLocalizations t, DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final hm =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (day == today) return '${t.quickToday} $hm';
    if (today.difference(day).inDays == 1) return t.yesterday;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

/// A person's balance as the lists show it: red (a customer owes) or amber (the vendor owes a trader), «مسدّد», or a
/// credit; one line per currency.
class StandingText extends StatelessWidget {
  const StandingText({super.key, required this.customer, this.large = false});

  final CustomerItem customer;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final size = large ? 30.0 : 15.5;
    if (customer.standing == CustomerStanding.settled) {
      return Text(t.customerSettled,
          style: TextStyle(
              fontSize: large ? 22 : 14,
              fontWeight: FontWeight.w600,
              color: AppColors.ink3));
    }
    final owes = customer.standing == CustomerStanding.owes;
    final color = !owes
        ? AppColors.income
        : customer.isTrader
            ? AppColors.payable
            : AppColors.expense;
    return Column(
      crossAxisAlignment:
          large ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        for (final b in customer.balances)
          Text(
              Money.show(b.amount.abs(),
                  exponent: b.exponent, currency: b.currency),
              style: TextStyle(
                  fontSize: size, fontWeight: FontWeight.w700, color: color)),
        Text(
            owes
                ? (customer.isTrader ? t.traderOwedLabel : t.customerOwesLabel)
                : t.personInCredit,
            style: TextStyle(fontSize: large ? 13 : 11, color: AppColors.ink3)),
      ],
    );
  }
}
