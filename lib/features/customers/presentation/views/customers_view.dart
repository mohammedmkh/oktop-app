import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/soft_header.dart';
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
/// the two tabs, one dark card with the big figure, the shortcuts, a search with its sort button, the filters with
/// their counts, and a card for each person with their balance.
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
          backgroundColor: AppColors.paper,
          floatingActionButtonLocation: state.voiceEnabled
              ? FloatingActionButtonLocation.centerFloat
              : null,
          floatingActionButton: state.voiceEnabled
              ? _SentenceBar(
                  onAdd: () => context.push(
                      '/customers/new?kind=${state.personal ? 'customer' : state.kind}'))
              : FloatingActionButton.extended(
                  backgroundColor: AppColors.deep,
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
                            fillColor: AppColors.paperField,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide: const BorderSide(
                                    color: AppColors.paperLine)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide:
                                    const BorderSide(color: AppColors.deep)),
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
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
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
                    separatorBuilder: (_, __) => const SizedBox(height: 7),
                    itemBuilder: (_, i) => _PersonRow(
                        person: visible[i], personal: state.personal),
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
              color: AppColors.paperCard,
              elevation: 3,
              shadowColor: const Color(0x330B3C2D),
              shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.paperLine)),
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
                          color: AppColors.deep),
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
            backgroundColor: AppColors.deep,
            foregroundColor: Colors.white,
            onPressed: onAdd,
            child: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
    );
  }
}

/// Customers | traders as one segmented control.
class _KindTabs extends StatelessWidget {
  const _KindTabs({required this.state});

  final CustomersListState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<CustomersListCubit>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: AppColors.paperField, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final k in const ['customer', 'trader'])
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => cubit.setKind(k),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: state.kind == k
                          ? AppColors.paperCard
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11)),
                  child: Text(
                    k == 'trader' ? t.tabTraders : t.tabCustomers,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            state.kind == k ? FontWeight.w700 : FontWeight.w500,
                        color: state.kind == k
                            ? AppColors.heroEnd
                            : AppColors.ink2),
                  ),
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
        margin: const EdgeInsetsDirectional.only(end: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
            color: selected ? AppColors.deep : Colors.transparent,
            borderRadius: BorderRadius.circular(16)),
        child: Text.rich(TextSpan(children: [
          TextSpan(
              text: label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Colors.white : AppColors.ink2)),
          TextSpan(
              text: '  $count',
              style: TextStyle(
                  fontSize: 11.5,
                  color: selected ? Colors.white70 : AppColors.ink3)),
        ])),
      ),
    );
  }
}

/// A shortcut under the card; the [main] one is filled.
class _Pill extends StatelessWidget {
  const _Pill(
      {required this.icon,
      required this.label,
      this.onTap,
      this.badge = 0,
      this.main = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final int badge;
  final bool main;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
            color: main ? AppColors.deep : AppColors.paperCard,
            border:
                Border.all(color: main ? AppColors.deep : AppColors.paperLine),
            borderRadius: BorderRadius.circular(20)),
        // a long word shrinks rather than overflows on a narrow phone
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: main ? Colors.white : AppColors.deep),
              const SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: main ? Colors.white : AppColors.ink)),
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

/// The dark card: the one big figure, the late share of it, what came in this month, and the shortcuts under it.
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
    const white = TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white);
    final late =
        lateOwed > 0 && total > 0 ? (lateOwed / total).clamp(0.0, 1.0) : 0.0;
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: traders
                    ? const [AppColors.heroOweStart, AppColors.heroOweEnd]
                    : const [AppColors.heroStart, AppColors.heroEnd]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: (traders ? AppColors.heroOweEnd : AppColors.heroEnd)
                      .withValues(alpha: .24),
                  blurRadius: 24,
                  offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  state.personal
                      ? t.peopleOwedToMe
                      : traders
                          ? t.totalWeOwe
                          : t.totalOwedToYou,
                  style: const TextStyle(fontSize: 13, color: Colors.white70)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(owed.isEmpty ? '0' : show(owed.first),
                    style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: AppColors.gold)),
              ),
              for (final a in owed.skip(1)) Text(show(a), style: white),
              // a personal notebook: what he owes the people, under what they owe him
              for (final a in state.iOweTotal)
                Text('${t.peopleIOwe} ${show(a)}',
                    style: white.copyWith(color: AppColors.gold)),
              // how much of the figure is late (red), the rest is not (green)
              if (late > 0) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: late,
                    minHeight: 6,
                    color: AppColors.onHeroLate,
                    backgroundColor: AppColors.onHeroIncome,
                  ),
                ),
              ],
              const SizedBox(height: 7),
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
                          color: AppColors.onHeroIncome),
                      const SizedBox(width: 3),
                      Text(
                          '${showMoved(moved.first)} ${traders ? t.totalPaidMonth : t.totalReceivedMonth}',
                          style: white.copyWith(
                              fontSize: 12.5, color: AppColors.onHeroIncome)),
                    ]),
                  if (lateOwed > 0)
                    Text(
                        '${Money.show(lateOwed, exponent: owed.first.exponent, currency: owed.first.currency, whole: true)} ${t.filterLate}',
                        style: white.copyWith(
                            fontSize: 12.5, color: AppColors.onHeroLate)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: [
              if (!traders) ...[
                Expanded(
                  child: _Pill(
                    icon: Icons.event_note_rounded,
                    label: t.actionCollect,
                    badge: state.lateCount,
                    main: true,
                    onTap: () => context.push('/reminders'),
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: _Pill(
                    icon: Icons.bar_chart_rounded,
                    label: t.navReports,
                    onTap: onReports),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: _Pill(
                  icon: Icons.history_rounded,
                  label: t.settingsRecords,
                  onTap: () => context.push('/records'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, required this.personal});

  final CustomerItem person;

  /// Customers and traders in one list: each balance says which way it goes.
  final bool personal;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final late = CustomersListState.isLate(person, DateTime.now());
    final last = DateTime.tryParse(person.lastEntryAt ?? '')?.toLocal();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppColors.paperCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.paperLine)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push('/customers/${person.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                PersonAvatar(name: person.name, size: 42, solid: true),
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
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600)),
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
                          ] else if (person.limitLevel ==
                              DebtLimitLevel.near) ...[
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
                      Text(
                          last == null
                              ? t.noMovesYet
                              : '${t.lastMove}: ${_when(t, last)}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.ink3)),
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
                              backgroundColor:
                                  Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StandingText(
                        customer: person,
                        plain: true,
                        // «يطلب منه» is said by the card above; keep the word where the list mixes both
                        label: personal ||
                            person.standing != CustomerStanding.owes),
                    if (late && last != null)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(
                            color: AppColors.expense,
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(
                            t.lateDays(DateTime.now().difference(last).inDays),
                            style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                      ),
                  ],
                ),
              ],
            ),
          ),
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
  const StandingText(
      {super.key,
      required this.customer,
      this.large = false,
      this.plain = false,
      this.label = true});

  final CustomerItem customer;
  final bool large;

  /// A customer's debt in plain ink instead of red (the debts book, where red means late).
  final bool plain;

  /// The word under the figure that says which way it goes.
  final bool label;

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
            : plain
                ? AppColors.ink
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
        if (label)
          Text(
              owes
                  ? (customer.isTrader
                      ? t.traderOwedLabel
                      : t.customerOwesLabel)
                  : t.personInCredit,
              style:
                  TextStyle(fontSize: large ? 13 : 11, color: AppColors.ink3)),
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
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _openSheet(context),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.paperCard,
          border: Border.all(color: AppColors.paperLine),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.swap_vert, size: 18, color: AppColors.deep),
          const SizedBox(width: 6),
          Text(short,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deep)),
        ]),
      ),
    );
  }

  /// The orders on a sheet from the bottom, the one in use marked.
  Future<void> _openSheet(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<PeopleSort>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.paperCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, bottom: 6),
              child: Text(t.sortBy,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            for (final s in PeopleSort.values)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).pop(s),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                      color:
                          s == sort ? AppColors.deepSoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(
                      child: Text(_sortName(t, s),
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  s == sort ? FontWeight.w700 : FontWeight.w400,
                              color:
                                  s == sort ? AppColors.deep : AppColors.ink)),
                    ),
                    if (s == sort)
                      const Icon(Icons.check_rounded,
                          size: 18, color: AppColors.deep),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onSelected(picked);
  }
}
