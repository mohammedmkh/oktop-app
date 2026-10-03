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

/// The ledger: entries by day, searchable by name or phone, with a range of days. All from the phone's database.
class LedgerView extends StatefulWidget {
  const LedgerView({super.key});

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

  static Color _color(String status) => switch (status) {
        'confirmed' => AppColors.confirmed,
        'debt' => AppColors.debt,
        _ => AppColors.unconfirmed,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.navRecords),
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
    String? day;
    for (final e in entries) {
      if (e.businessDate != day) {
        day = e.businessDate;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(day, style: Theme.of(context).textTheme.labelLarge),
        ));
      }
      rows.add(_EntryTile(entry: e, color: _color(e.status)));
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

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.color});

  final EntryItem entry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final repayment = entry.entryKind == 'repayment';
    final amount =
        '${repayment ? '-' : ''}${Money.format(entry.amount, exponent: entry.exponent)} ${entry.currency}';
    final kind = t.entryKind(entry.entryKind);
    return ListTile(
      leading: CircleAvatar(radius: 6, backgroundColor: color),
      title: Text(entry.name.isEmpty ? t.unknownName : entry.name),
      subtitle: Text([
        t.entryStatus(entry.status),
        if (kind.isNotEmpty) kind,
        if (entry.isDuplicateSuspected) t.entryDuplicateBadge,
      ].join('  •  ')),
      trailing: Text(amount,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      onTap: () => context.push('/entries/${entry.id}'),
    );
  }
}
