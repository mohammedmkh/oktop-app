import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/functions/navigation.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';
import 'package:oktop_app/features/home/presentation/cubit/dashboard_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The home tab: sync status, the day's numbers, and the two big actions.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appName),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            if (state is! DashboardLoadedState) {
              return const Center(child: CircularProgressIndicator());
            }
            final s = state.summary;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _TodayCard(summary: s),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        color: AppColors.unconfirmed,
                        label: t.homeUnconfirmed,
                        value: '${s.unconfirmedCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        color: AppColors.debt,
                        label: t.homeDebts,
                        value: _money(s, s.debtsTotal),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(t.homeSampleNote,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => customNavigate(context,
                      '/entries/new${state.debts ? '?kind=debt' : ''}'),
                  icon: const Icon(Icons.add),
                  label: Text(state.debts ? t.entryNewDebt : t.homeAdd),
                ),
                if (state.debts) ...[
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () =>
                        customNavigate(context, '/entries/new?kind=repayment'),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(t.entryNewRepayment),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => customNavigate(context, '/capture'),
                  icon: const Icon(Icons.document_scanner),
                  label: Text(t.homeCapture),
                ),
                if (state.debts) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => customNavigate(context, '/customers'),
                    icon: const Icon(Icons.groups_outlined),
                    label: Text(t.homeCustomers),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => customNavigate(context, '/captures'),
                  icon: const Icon(Icons.collections_bookmark_outlined),
                  label: Text(t.homePages),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _money(DashboardSummary s, int minor) =>
    '${Money.format(minor, exponent: s.exponent)} ${s.currency}';

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.homeToday, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_money(summary, summary.todayTotal),
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(t.homeTodayCount(summary.todayCount)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: color.withValues(alpha: 0.10),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color)),
            const SizedBox(height: 6),
            Text(value,
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
