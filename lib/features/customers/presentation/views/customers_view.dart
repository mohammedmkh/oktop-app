import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
import 'package:oktop_app/core/widgets/person_avatar.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/widgets/debt_limit_strip.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/features/voice_entry/presentation/widgets/sentence_sheet.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The debts book: the customers (what they owe the vendor) or the traders (what the vendor owes them): a light title,
/// the two tabs, one soft card with the big figure, quiet shortcuts, a search with its sort button, the filters with
/// their counts, and the list with each one's balance.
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
          floatingActionButtonLocation: state.voiceEnabled
              ? FloatingActionButtonLocation.centerFloat
              : null,
          floatingActionButton: state.voiceEnabled
              ? _SentenceBar(
                  onAdd: () => context.push(
                      '/customers/new?kind=${state.personal ? 'customer' : state.kind}'))
              : FloatingActionButton.extended(
                  backgroundColor: AppColors.brand,
                  foregroundColor: Colors.white,
                  onPressed: () => context.push(
                      '/customers/new?kind=${state.personal ? 'customer' : state.kind}'),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: Text(
                      state.personal
                          ? t.addPerson
                          : state.traders
                              ? t.addTrader
                              : t.addCustomerShort,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
                  builder: (context, info) => SoftHeader(
                    subtitle: info?.name,
                    title: t.navDebts,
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
              if (!state.personal)
                SliverToBoxAdapter(child: _KindTabs(state: state)),
              SliverToBoxAdapter(
                  child: _Summary(state: state, onReports: onReports)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: cubit.setSearch,
                          decoration: InputDecoration(
                            hintText: state.traders
                                ? t.searchTraders
                                : t.searchCustomers,
                            prefixIcon:
                                const Icon(Icons.search, color: AppColors.ink3),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide:
                                    const BorderSide(color: AppColors.line)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide:
                                    const BorderSide(color: AppColors.brand)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SortButton(sort: state.sort, onSelected: cubit.setSort),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      for (final f in state.filters)
                        _FilterTab(
                          label: switch (f) {
                            PeopleFilter.all => t.filterAll,
                            PeopleFilter.owing =>
                              state.traders ? t.filterWeOwe : t.filterOwing,
                            PeopleFilter.weOwe => t.peopleIOwe,
                            PeopleFilter.late => t.filterLate,
                            PeopleFilter.settled => t.filterSettled,
                          },
                          count: state.countOf(f),
                          selected: state.filter == f,
                          onTap: () => cubit.setFilter(f),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Text(t.sortedBy(_sortName(t, state.sort)),
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.ink3)),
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
                        state.personal
                            ? t.peopleEmpty
                            : state.traders
                                ? t.tradersEmpty
                                : t.customersEmpty,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.ink2)),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(bottom: 96),
                  sliver: SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: AppColors.line),
                    itemBuilder: (_, i) => _PersonRow(person: visible[i]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The bar at the bottom when the operator turned writing by sentence on: tap it, type «أبو أحمد أخذ بمية», confirm. A
/// round + beside it still adds a person.
class _SentenceBar extends StatelessWidget {
  const _SentenceBar({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.white,
              elevation: 3,
              shadowColor: const Color(0x330B3C2D),
              shape:
                  const StadiumBorder(side: BorderSide(color: AppColors.line)),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => SentenceSheet.show(context),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      const Icon(Icons.edit_note_rounded,
                          color: AppColors.brand),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(t.voiceBarHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.ink3, fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FloatingActionButton(
            heroTag: 'add-person',
            backgroundColor: AppColors.brand,
            foregroundColor: Colors.white,
            onPressed: onAdd,
            child: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
    );
  }
}

/// Customers | traders as two words with a line under the open one.
class _KindTabs extends StatelessWidget {
  const _KindTabs({required this.state});

  final CustomersListState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<CustomersListCubit>();
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          for (final k in const ['customer', 'trader'])
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => cubit.setKind(k),
              child: Container(
                margin: const EdgeInsetsDirectional.only(end: 24),
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 9),
                decoration: BoxDecoration(
                  border: Border(
                      bottom: BorderSide(
                          width: 2.5,
                          color: state.kind == k
                              ? AppColors.brand
                              : Colors.transparent)),
                ),
                child: Text(
                  k == 'trader' ? t.tabTraders : t.tabCustomers,
                  style: TextStyle(
                      fontSize: 14.5,
                      fontWeight:
                          state.kind == k ? FontWeight.w600 : FontWeight.w500,
                      color: state.kind == k ? AppColors.ink : AppColors.ink3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab(
      {required this.label,
      required this.count,
      required this.selected,
      required this.onTap});

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsetsDirectional.only(end: 18),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  width: 2,
                  color: selected ? AppColors.ink : Colors.transparent)),
        ),
        child: Text.rich(TextSpan(children: [
          TextSpan(
              text: label,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.ink : AppColors.ink3)),
          TextSpan(
              text: '  $count',
              style: TextStyle(
                  fontSize: 11.5,
                  color: selected ? AppColors.ink2 : AppColors.ink3)),
        ])),
      ),
    );
  }
}

/// A quiet outlined shortcut.
class _Pill extends StatelessWidget {
  const _Pill(
      {required this.icon, required this.label, this.onTap, this.badge = 0});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              Icon(icon, size: 17, color: AppColors.brand),
              const SizedBox(width: 5),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
              if (badge > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                      color: AppColors.expense,
                      borderRadius: BorderRadius.circular(9)),
                  child: Text('$badge',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The soft card: the one big figure, what came in this month and what is late, and the shortcuts under it.
class _Summary extends StatelessWidget {
  const _Summary({required this.state, this.onReports});

  final CustomersListState state;
  final VoidCallback? onReports;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final owed = state.owedTotal;
    final moved = state.movedThisMonth.entries.toList();
    String show(CurrencyAmount a) => Money.show(a.amount,
        exponent: a.exponent, currency: a.currency, whole: true);
    final exponents = {for (final a in owed) a.currency: a.exponent};
    String showMoved(MapEntry<String, int> m) => Money.show(m.value,
        exponent: exponents[m.key] ?? 2, currency: m.key, whole: true);
    final traders = state.traders;
    final total = owed.isEmpty ? 0 : owed.first.amount;
    final lateOwed = state.lateOwed;
    const small = TextStyle(fontSize: 12.5, color: AppColors.ink2);
    return Column(
      children: [
        TintCard(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          color: traders ? AppColors.tintAmber : AppColors.tintGreen,
          edge: traders ? AppColors.tintAmberEdge : AppColors.tintGreenEdge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  state.personal
                      ? t.peopleOwedToMe
                      : traders
                          ? t.totalWeOwe
                          : t.totalOwedToYou,
                  style: small),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(owed.isEmpty ? '0' : show(owed.first),
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: traders ? AppColors.payable : AppColors.ink)),
              ),
              for (final a in owed.skip(1))
                Text(show(a),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              // a personal notebook: what he owes the people, under what they owe him
              for (final a in state.iOweTotal)
                Text('${t.peopleIOwe} ${show(a)}',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.payable)),
              const SizedBox(height: 4),
              Wrap(
                spacing: 14,
                runSpacing: 2,
                children: [
                  if (moved.isNotEmpty)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                          traders
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          size: 14,
                          color: AppColors.income),
                      const SizedBox(width: 3),
                      Text(
                          '${showMoved(moved.first)} ${traders ? t.totalPaidMonth : t.totalReceivedMonth}',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.income)),
                    ]),
                  if (lateOwed > 0)
                    Text(
                        '${Money.show(lateOwed, exponent: owed.first.exponent, currency: owed.first.currency, whole: true)} ${t.filterLate}',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.expense)),
                ],
              ),
              if (lateOwed > 0 && total > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (lateOwed / total).clamp(0.0, 1.0),
                    minHeight: 5,
                    color: AppColors.expense,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
          child: Row(
            children: [
              if (!traders)
                _Pill(
                  icon: Icons.event_note_rounded,
                  label: t.actionCollect,
                  badge: state.lateCount,
                  onTap: () => context.push('/reminders'),
                ),
              _Pill(
                  icon: Icons.bar_chart_rounded,
                  label: t.navReports,
                  onTap: onReports),
              _Pill(
                icon: Icons.history_rounded,
                label: t.settingsRecords,
                onTap: () => context.push('/records'),
              ),
            ],
          ),
        ),
      ],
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            PersonAvatar(
                name: person.name,
                size: 44,
                soft: true,
                trader: person.isTrader),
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
                    ],
                  ),
                  if (late && last != null)
                    Row(children: [
                      Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                              color: AppColors.expense,
                              shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(t.lateDays(DateTime.now().difference(last).inDays),
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.expense)),
                    ])
                  else
                    Text(
                        last == null
                            ? t.noMovesYet
                            : '${t.lastMove}: ${_when(t, last)}',
                        style: const TextStyle(
                            fontSize: 12.5, color: AppColors.ink3)),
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

String _sortName(AppLocalizations t, PeopleSort s) => switch (s) {
      PeopleSort.largest => t.sortLargest,
      PeopleSort.smallest => t.sortSmallest,
      PeopleSort.name => t.sortName,
      PeopleSort.lastMove => t.sortLastMove,
      PeopleSort.newest => t.sortNewest,
    };

/// The sort button beside the search: it names the order in use and opens the list of orders.
class _SortButton extends StatelessWidget {
  const _SortButton({required this.sort, required this.onSelected});

  final PeopleSort sort;
  final ValueChanged<PeopleSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final short = switch (sort) {
      PeopleSort.largest => t.sortShortLargest,
      PeopleSort.smallest => t.sortShortSmallest,
      PeopleSort.name => t.sortShortName,
      PeopleSort.lastMove => t.sortShortLastMove,
      PeopleSort.newest => t.sortShortNewest,
    };
    return PopupMenuButton<PeopleSort>(
      tooltip: t.sortPeople,
      initialValue: sort,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final s in PeopleSort.values)
          CheckedPopupMenuItem(
              value: s, checked: sort == s, child: Text(_sortName(t, s))),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.brandSoft,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.swap_vert, size: 18, color: AppColors.brand),
          const SizedBox(width: 6),
          Text(short,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brand)),
        ]),
      ),
    );
  }
}
