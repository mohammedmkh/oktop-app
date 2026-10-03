import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/logic/ledger_templates.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_cubit.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The one-time setup: choose the type, then name and hide the columns and add extra ones.
class LedgerSetupView extends StatelessWidget {
  const LedgerSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<LedgerSetupCubit, LedgerSetupState>(
      listener: (context, state) {
        if (state.done) context.go('/');
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(t.setupTitle),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child:
              state.type == null ? const _ChooseType() : _Columns(state: state),
        ),
      ),
    );
  }
}

class _ChooseType extends StatelessWidget {
  const _ChooseType();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<LedgerSetupCubit>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(t.setupChooseType, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _TypeCard(
          icon: Icons.account_balance_wallet_outlined,
          title: t.setupPayments,
          hint: t.setupPaymentsHint,
          onTap: () => cubit.pickType(LedgerType.payments),
        ),
        const SizedBox(height: 12),
        _TypeCard(
          icon: Icons.menu_book_outlined,
          title: t.setupDebts,
          hint: t.setupDebtsHint,
          onTap: () => cubit.pickType(LedgerType.debts),
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard(
      {required this.icon,
      required this.title,
      required this.hint,
      required this.onTap});

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 36, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(hint),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Columns extends StatelessWidget {
  const _Columns({required this.state});

  final LedgerSetupState state;

  String _error(AppLocalizations t, String code) =>
      code == 'LEDGER_COLUMN_INVALID'
          ? t.errLedgerInvalid
          : t.failureText(Failure(code: code));

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cubit = context.read<LedgerSetupCubit>();
    final columns = ledgerTemplates[state.type]!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: state.submitting ? null : cubit.back,
            icon: const Icon(Icons.arrow_forward),
            label: Text(t.setupBack),
          ),
        ),
        Text(t.setupColumnsTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(t.setupColumnsHint),
        const SizedBox(height: 16),
        for (final c in columns)
          _ColumnRow(
            key: ValueKey('${state.type}-${c.key}'),
            column: c,
            label: state.labelOf(c),
            hidden: state.hidden.contains(c.key),
            enabled: !state.submitting,
          ),
        const SizedBox(height: 16),
        Text(t.setupExtraTitle, style: theme.textTheme.titleMedium),
        Text(t.setupExtraHint(maxExtraColumns)),
        const SizedBox(height: 8),
        for (final e in state.extra)
          _ExtraRow(
              key: ValueKey('extra-${e.id}'),
              draft: e,
              enabled: !state.submitting),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed:
                state.canAddExtra && !state.submitting ? cubit.addExtra : null,
            icon: const Icon(Icons.add),
            label: Text(t.setupExtraAdd),
          ),
        ),
        const Divider(height: 32),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.setupShowTime),
          value: state.showTime,
          onChanged: state.submitting ? null : cubit.setShowTime,
        ),
        const SizedBox(height: 8),
        Text(t.setupWarning,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.error)),
        const SizedBox(height: 16),
        if (state.failureCode != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(_error(t, state.failureCode!),
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        FilledButton(
          onPressed: state.canSubmit ? cubit.submit : null,
          child: state.submitting
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(t.setupConfirm),
        ),
      ],
    );
  }
}

class _ColumnRow extends StatelessWidget {
  const _ColumnRow({
    super.key,
    required this.column,
    required this.label,
    required this.hidden,
    required this.enabled,
  });

  final TemplateColumn column;
  final String label;
  final bool hidden;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<LedgerSetupCubit>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: label,
              enabled: enabled && !hidden,
              maxLength: maxColumnLabel,
              buildCounter: (_,
                      {required currentLength,
                      required isFocused,
                      maxLength}) =>
                  null,
              onChanged: (v) => cubit.rename(column.key, v),
            ),
          ),
          const SizedBox(width: 8),
          if (column.removable)
            Switch(
              value: !hidden,
              onChanged: enabled
                  ? (shown) => cubit.setHidden(column.key, !shown)
                  : null,
            )
          else
            Chip(label: Text(t.setupLockedColumn)),
        ],
      ),
    );
  }
}

class _ExtraRow extends StatelessWidget {
  const _ExtraRow({super.key, required this.draft, required this.enabled});

  final ExtraDraft draft;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<LedgerSetupCubit>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: draft.label,
              enabled: enabled,
              maxLength: maxColumnLabel,
              buildCounter: (_,
                      {required currentLength,
                      required isFocused,
                      maxLength}) =>
                  null,
              decoration: InputDecoration(labelText: t.setupExtraLabel),
              onChanged: (v) => cubit.renameExtra(draft.id, v),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: enabled ? () => cubit.removeExtra(draft.id) : null,
          ),
        ],
      ),
    );
  }
}
