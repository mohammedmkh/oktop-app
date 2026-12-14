import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/entries/presentation/entries_texts.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// A day as the vendor says it: today, yesterday, or the weekday and the date.
String ledgerDayLabel(AppLocalizations t, String iso, DateTime now) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(DateTime(d.year, d.month, d.day)).inDays;
  if (diff == 0) return '${t.ledgerToday}  $iso';
  if (diff == 1) return '${t.ledgerYesterday}  $iso';
  return '${t.ledgerWeekdays.split(',')[d.weekday - 1]}  $iso';
}

/// What came in and what went out that day, per currency (a debt is not cash: it is left out).
String ledgerDayTotals(AppLocalizations t, List<EntryItem> day) {
  final income = <String, int>{};
  final expense = <String, int>{};
  final exponents = <String, int>{};
  for (final e in day) {
    exponents[e.currency] = e.exponent;
    if (e.entryKind == 'expense') {
      expense[e.currency] = (expense[e.currency] ?? 0) + e.amount;
    } else if (e.entryKind != 'debt') {
      income[e.currency] = (income[e.currency] ?? 0) + e.amount;
    }
  }
  String join(Map<String, int> m) => [
        for (final c in m.entries)
          '${Money.format(c.value, exponent: exponents[c.key] ?? 2)} ${c.key}'
      ].join(' + ');
  return [
    if (income.isNotEmpty) t.ledgerDayIncome(join(income)),
    if (expense.isNotEmpty) t.ledgerDayExpense(join(expense)),
  ].join('   •   ');
}

/// The ledger: entries by day, searchable by name or phone, with a range of days. All from the phone's database.
class LedgerView extends StatefulWidget {
  const LedgerView({super.key, this.title});

  /// Another title than "records" (the page whose entries are shown).
  final String? title;

  @override
  State<LedgerView> createState() => _LedgerViewState();
}

class _LedgerViewState extends State<LedgerView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        context.read<EntriesListCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today.subtract(
          Duration(days: context.read<EntriesListCubit>().state.windowDays)),
      lastDate: today,
    );
    if (picked != null && mounted) {
      context
          .read<EntriesListCubit>()
          .setRange(_iso(picked.start), _iso(picked.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? t.navRecords),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      body: BlocBuilder<EntriesListCubit, EntriesListState>(
        builder: (context, state) {
          final cubit = context.read<EntriesListCubit>();
          final hasRange = state.query.from != null;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: cubit.setSearch,
                        decoration: InputDecoration(
                          hintText: t.ledgerSearch,
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: t.ledgerRange,
                      onPressed: _pickRange,
                      icon: const Icon(Icons.date_range),
                    ),
                  ],
                ),
              ),
              _KindFilter(
                selected: state.query.kinds?.firstOrNull,
                onSelected: cubit.setKind,
              ),
              if (hasRange)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InputChip(
                      label: Text('${state.query.from} → ${state.query.to}'),
                      onDeleted: () => cubit.setRange(null, null),
                      deleteButtonTooltipMessage: t.ledgerAllDays,
                    ),
                  ),
                ),
              Expanded(child: _list(context, state, t)),
            ],
          );
        },
      ),
    );
  }

  Widget _list(
      BuildContext context, EntriesListState state, AppLocalizations t) {
    final entries = state.entries;
    // an online read that did not work: say it needs internet, never show a partial list as if it were complete
    if (state.online && state.failureCode != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.failureCode == 'NETWORK_ERROR' ||
                        state.failureCode == 'TIMEOUT'
                    ? t.ledgerNeedsInternet(state.windowDays)
                    : t.failureText(Failure(code: state.failureCode!)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: context.read<EntriesListCubit>().retryOnline,
                child: Text(t.ledgerRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (entries == null || (state.online && state.loading && entries.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (entries.isEmpty) return Center(child: Text(t.ledgerEmpty));
    final rows = <Widget>[];
    final now = DateTime.now();
    // the list is newest day first: the entries of one day sit together
    final byDay = <String, List<EntryItem>>{};
    for (final e in entries) {
      byDay.putIfAbsent(e.businessDate, () => []).add(e);
    }
    for (final d in byDay.entries) {
      final totals = ledgerDayTotals(t, d.value);
      rows.add(Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ledgerDayLabel(t, d.key, now),
                style: Theme.of(context).textTheme.labelLarge),
            if (totals.isNotEmpty)
              Text(totals, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ));
      for (final e in d.value) {
        rows.add(_EntryTile(entry: e));
      }
    }
    return ListView(
      controller: _scroll,
      children: [
        if (state.online)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(t.ledgerFromServer,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ...rows,
        if (state.loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

/// The kinds a vendor filters by: one chip each.
class _KindFilter extends StatelessWidget {
  const _KindFilter({required this.selected, required this.onSelected});

  final String? selected;
  final void Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final items = <(String?, String)>[
      (null, t.ledgerFilterAll),
      ('payment', t.entryKindIncome),
      ('expense', t.entryKindExpense),
      ('debt', t.entryKindDebt),
      ('repayment', t.entryKindRepayment),
    ];
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final it in items)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(it.$2),
                selected: selected == it.$1,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onSelected(it.$1),
              ),
            ),
        ],
      ),
    );
  }
}

/// One entry: an icon coloured by its kind, the name (or the note when there is no name), the kind, the amount.
class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final EntryItem entry;

  static Color _color(String kind) => switch (kind) {
        'expense' => AppColors.expense,
        'debt' => AppColors.accent,
        _ => AppColors.income,
      };

  static IconData _icon(String kind) => switch (kind) {
        'expense' => Icons.north_east,
        'debt' => Icons.receipt_long_outlined,
        'repayment' => Icons.check_circle_outline,
        _ => Icons.south_west,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final kind = entry.entryKind;
    final color = _color(kind);
    final sign = kind == 'expense' ? '-' : '';
    final amount =
        '$sign${Money.format(entry.amount, exponent: entry.exponent)} ${entry.currency}';
    final hasName = entry.name.isNotEmpty;
    final note = entry.note.trim();
    // no name: the note says what it is, on top
    final title = hasName
        ? entry.name
        : (note.isNotEmpty ? note : t.unknownName);
    final kindLabel = kind == 'payment' ? t.entryKindIncome : t.entryKind(kind);
    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(_icon(kind), size: 18, color: color),
      ),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([
            kindLabel,
            if (entry.source == 'capture') '📷 ${t.ledgerFromPhoto}',
            if (entry.isDuplicateSuspected) t.entryDuplicateBadge,
          ].join('  •  ')),
          if (hasName && note.isNotEmpty)
            Text(note, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (entry.refused)
            Text(t.entryRefused,
                style: const TextStyle(color: AppColors.expense)),
        ],
      ),
      trailing: Text(amount,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: color)),
      onTap: () => context.push('/entries/${entry.id}'),
    );
  }
}
