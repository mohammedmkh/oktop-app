import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The cash book: the cash per currency, two big buttons (income, expense), a few shortcuts and the latest entries.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<BusinessInfoCubit, BusinessInfo?>(
          builder: (context, info) => Text(
              (info?.name.isNotEmpty ?? false) ? info!.name : t.navCash,
              overflow: TextOverflow.ellipsis),
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<CashBookCubit, CashBookState>(
          builder: (context, state) {
            if (!state.loaded) {
              return const Center(child: CircularProgressIndicator());
            }
            final recent = state.recentOfCurrent;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _BalanceCard(state: state),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _BigAction(
                        label: t.cashAddIncome,
                        icon: Icons.add,
                        color: AppColors.income,
                        onTap: () => context.push('/entries/new?kind=payment'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BigAction(
                        label: t.cashAddExpense,
                        icon: Icons.remove,
                        color: AppColors.expense,
                        onTap: () => context.push('/entries/new?kind=expense'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // the operator can switch reading off: then there is nothing about it on the screen
                    if (state.captureEnabled) ...[
                      _Shortcut(
                        icon: Icons.document_scanner_outlined,
                        label: t.cashShortcutRead,
                        onTap: () => context.push('/capture'),
                      ),
                      _Shortcut(
                        icon: Icons.collections_bookmark_outlined,
                        label: t.cashShortcutPages,
                        onTap: () => context.push('/captures'),
                      ),
                    ],
                    _Shortcut(
                      icon: Icons.receipt_long_outlined,
                      label: t.cashShortcutRecords,
                      onTap: () => context.push('/records'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('${t.cashRecent} (${recent.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.brand, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(t.cashRecentEmpty,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade600)),
                    ),
                  )
                else
                  for (final e in recent) _EntryTile(entry: e),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _amount(int minor, int exponent) =>
    Money.format(minor, exponent: exponent);

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.state});

  final CashBookState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final figures = state.figures!;
    final f = state.current ??
        const CashFigure(
            currency: '', exponent: 2, balance: 0, income: 0, expense: 0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(t.cashBalance,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: AppColors.brand)),
                const Spacer(),
                // more than one currency: a light switch between them, never one mixed total
                if (figures.length > 1)
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final x in figures)
                        ChoiceChip(
                          label: Text(x.currency),
                          selected: x.currency == f.currency,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => context
                              .read<CashBookCubit>()
                              .select(x.currency),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_amount(f.balance, f.exponent)} ${f.currency}',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: f.balance < 0 ? AppColors.expense : AppColors.brand,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Flow(
                    label: t.cashIncome,
                    value: _amount(f.income, f.exponent),
                    color: AppColors.income),
                const SizedBox(width: 24),
                _Flow(
                    label: t.cashExpense,
                    value: _amount(f.expense, f.exponent),
                    color: AppColors.expense),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value,
              style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ],
      );
}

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
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                        color: color,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Icon(icon, color: AppColors.brand),
              ),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final EntryItem entry;

  /// "09:05" from the ISO instant the entry was recorded.
  String _time() {
    final d = DateTime.tryParse(entry.recordedAt)?.toLocal();
    if (d == null) return entry.businessDate;
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${entry.businessDate}  $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final out = entry.entryKind == 'expense';
    final color = out ? AppColors.expense : AppColors.income;
    final title = entry.name.isNotEmpty
        ? entry.name
        : (entry.note.isNotEmpty
            ? entry.note
            : (out ? t.entryKindExpense : t.entryKindIncome));
    final subtitle = [
      _time(),
      if (entry.name.isNotEmpty && entry.note.isNotEmpty) entry.note,
      if (entry.entryKind == 'repayment') t.entryKindRepayment,
    ].join('  •  ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(out ? Icons.remove : Icons.add, color: color),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle),
      trailing: Text(
        '${out ? '−' : '+'}${_amount(entry.amount, entry.exponent)} ${entry.currency}',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
      onTap: () => context.push('/entries/${entry.id}'),
    );
  }
}
