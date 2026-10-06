import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/limit_reached_card.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/review_cubit.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/presentation/entries_texts.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Review a read page: fix what the reading got wrong, choose the lines, save.
/// The cells shown come from the vendor's ledger columns.
class ReviewView extends StatelessWidget {
  const ReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.reviewTitle),
        actions: [
          IconButton(
            tooltip: t.reviewGuideTooltip,
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push('/capture-guide'),
          ),
        ],
      ),
      body: BlocConsumer<ReviewCubit, ReviewState>(
        listener: (context, state) {
          if (state.phase == ReviewPhase.saved) {
            // what was saved is on the phone already; send it now if there is a connection
            context.read<SyncCubit>().sync();
            context.pop();
          }
          if (state.phase == ReviewPhase.ready &&
              state.failureCode != null &&
              state.limitInfo == null) {
            showToast(t.pageFailure(state.failureCode!));
          }
        },
        builder: (context, state) {
          final reviewContext = state.context;
          if (state.phase == ReviewPhase.loading || reviewContext == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(t.reviewLoading),
                ],
              ),
            );
          }
          if (state.phase == ReviewPhase.failed) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(t.pageFailure(state.failureCode ?? ''),
                    textAlign: TextAlign.center),
              ),
            );
          }
          final saving = state.phase == ReviewPhase.saving;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.limitInfo != null) ...[
                      LimitReachedCard(info: state.limitInfo!),
                      const SizedBox(height: 12),
                    ],
                    if (state.page != null) _PageWarnings(page: state.page!),
                    for (final row in state.rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RowCard(
                          key: ValueKey('row-${row.rowIndex}'),
                          row: row,
                          context: reviewContext,
                          needsFix: state.rowNeedsFix(row),
                          enabled: !saving,
                          suggestions: state.suggestions[row.rowIndex] ?? const [],
                          awaiting: row.awaitsConfirmation(
                              debts: reviewContext.debts),
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.awaitingPlainCount > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            onPressed: saving
                                ? null
                                : context.read<ReviewCubit>().confirmAllPlain,
                            child: Text(t.reviewConfirmAllPlain),
                          ),
                        ),
                      FilledButton(
                    onPressed: state.canSaveNow && !saving
                        ? () => context.read<ReviewCubit>().save()
                        : null,
                    child: saving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(state.awaitingCount > 0
                            ? t.reviewNeedConfirm(state.awaitingCount)
                            : state.saveCount > 0
                                ? t.reviewSave(state.saveCount)
                                : t.reviewNothingSelected),
                  ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PageWarnings extends StatelessWidget {
  const _PageWarnings({required this.page});

  final PageInfo page;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final notes = <Widget>[
      if (page.kind == PageKind.repeat) Text(t.reviewWarnRepeat),
      if (page.kind == PageKind.continuation) Text(t.reviewContinuation),
      if (page.kind == PageKind.possibleWrongDate &&
          page.suggestedDate != null) ...[
        Text(t.reviewWarnWrongDate(page.suggestedDate!)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () =>
                context.read<ReviewCubit>().setDateForAll(page.suggestedDate!),
            child: Text(t.reviewUseDate),
          ),
        ),
      ],
      for (final d in page.writtenDates) Text(t.reviewWarnWritten(d)),
    ];
    if (notes.isEmpty) return const SizedBox.shrink();
    return Card(
      color: AppColors.unconfirmed.withValues(alpha: 0.12),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: notes,
        ),
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    super.key,
    required this.row,
    required this.context,
    required this.needsFix,
    required this.enabled,
    required this.suggestions,
    required this.awaiting,
  });

  final ReviewRow row;
  final ReviewContext context;
  final bool needsFix;
  final bool enabled;

  /// Customers matching the typed name (the smart name field).
  final List<KnownContact> suggestions;

  /// Ready to save, waiting for the vendor confirmation.
  final bool awaiting;

  static String _plain(int minor, int exponent) =>
      Money.format(minor, exponent: exponent).replaceAll(',', '');

  InputDecoration _decoration(String label, ReviewField field,
          {String? error}) =>
      InputDecoration(
        labelText: label,
        errorText: error,
        isDense: true,
        filled: row.doubtful.contains(field),
        fillColor: AppColors.unconfirmed.withValues(alpha: 0.15),
      );

  @override
  Widget build(BuildContext buildContext) {
    final t = AppLocalizations.of(buildContext)!;
    final cubit = buildContext.read<ReviewCubit>();
    final exponent = context.exponents[row.currency] ?? 2;
    // a debt or a repayment (and any line of the old debts notebook) belongs to a customer
    final debtLike = context.debts || row.needsCustomer;
    final expense = row.kind == 'expense';

    // a line the notebook already shows as recorded or crossed out: faded and off, one tap brings it back
    if (row.isFaded && !row.selected) {
      return Opacity(
        opacity: 0.6,
        child: Card(
          elevation: 0,
          child: ListTile(
            title: Text(row.name.isEmpty ? t.unknownName : row.name),
            subtitle: Text(row.state == ResultRowState.crossedOut
                ? t.reviewRowCrossed
                : t.reviewRowAlready),
            trailing: TextButton(
              onPressed:
                  enabled ? () => cubit.setSelected(row.rowIndex, true) : null,
              child: Text(t.reviewRowRestore),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(
          color: needsFix
              ? Theme.of(buildContext).colorScheme.error
              : Theme.of(buildContext).dividerColor,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Checkbox(
                  value: row.selected,
                  onChanged: enabled
                      ? (v) => cubit.setSelected(row.rowIndex, v ?? false)
                      : null,
                ),
                Text(t.reviewRowNumber(row.rowIndex + 1),
                    style: Theme.of(buildContext).textTheme.titleSmall),
              ],
            ),
            // what the line is: it decides where the line goes
            _KindBar(row: row, enabled: enabled),
            const SizedBox(height: 10),
            if (!expense && (context.showName || debtLike)) ...[
              TextFormField(
                key: ValueKey('name-${row.rowIndex}-${row.contactId}'),
                initialValue: row.name,
                enabled: enabled,
                decoration: _decoration(
                  debtLike ? t.reviewFieldCustomer : t.reviewFieldName,
                  ReviewField.name,
                  error: needsFix && debtLike && row.name.trim().isEmpty
                      ? t.reviewCustomerRequired
                      : null,
                ),
                onChanged: (v) => cubit.setName(row.rowIndex, v),
              ),
              // the customers that look like what was typed: tap one instead of retyping
              if (suggestions.isNotEmpty && row.contactId == null)
                Wrap(
                  spacing: 6,
                  children: [
                    for (final k in suggestions)
                      ActionChip(
                        avatar: const Icon(Icons.person_outline, size: 16),
                        label: Text(k.name),
                        onPressed: enabled
                            ? () => cubit.pickContact(row.rowIndex, k)
                            : null,
                      ),
                  ],
                ),
              // no matching customer: the name is added as a new one when the page is saved
              if (debtLike && row.contactId == null && row.name.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.person_add_alt,
                          size: 16, color: AppColors.brand),
                      const SizedBox(width: 6),
                      Text(t.reviewNewCustomer,
                          style: const TextStyle(color: AppColors.brand)),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
            ],
            TextFormField(
              key: ValueKey('amount-${row.rowIndex}'),
              initialValue:
                  row.amount == null ? '' : _plain(row.amount!, exponent),
              enabled: enabled,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: _decoration(
                '${t.reviewFieldAmount} (${row.currency})',
                ReviewField.amount,
                error: needsFix && row.amount == null
                    ? t.reviewAmountInvalid
                    : null,
              ),
              onChanged: (v) => cubit.setAmountText(row.rowIndex, v),
            ),
            const SizedBox(height: 10),
            if (!expense && context.showPhone) ...[
              TextFormField(
                key: ValueKey('phone-${row.rowIndex}'),
                initialValue: row.phone,
                enabled: enabled,
                keyboardType: TextInputType.phone,
                decoration: _decoration(t.reviewFieldPhone, ReviewField.phone),
                onChanged: (v) => cubit.setPhone(row.rowIndex, v),
              ),
              const SizedBox(height: 10),
            ],
            if (row.kind == 'payment' && context.showChannel && !context.debts) ...[
              DropdownButtonFormField<String?>(
                key: ValueKey('channel-${row.rowIndex}'),
                initialValue: context.channels.any((c) => c.id == row.channelId)
                    ? row.channelId
                    : null,
                decoration:
                    _decoration(t.reviewFieldChannel, ReviewField.channel),
                items: [
                  DropdownMenuItem<String?>(
                      value: null, child: Text(t.reviewNoChannel)),
                  for (final c in context.channels)
                    DropdownMenuItem<String?>(
                        value: c.id, child: Text(c.label)),
                ],
                onChanged:
                    enabled ? (v) => cubit.setChannel(row.rowIndex, v) : null,
              ),
              const SizedBox(height: 10),
            ],
            if (row.kind == 'payment' && !context.debts) ...[
              DropdownButtonFormField<String>(
                key: ValueKey('status-${row.rowIndex}'),
                initialValue: row.status,
                decoration:
                    _decoration(t.reviewFieldStatus, ReviewField.status),
                items: [
                  DropdownMenuItem(
                      value: 'confirmed', child: Text(t.reviewStatusConfirmed)),
                  DropdownMenuItem(
                      value: 'unverified',
                      child: Text(t.reviewStatusUnverified)),
                  DropdownMenuItem(
                      value: 'debt', child: Text(t.reviewStatusDebt)),
                ],
                onChanged: enabled
                    ? (v) => v == null ? null : cubit.setStatus(row.rowIndex, v)
                    : null,
              ),
              const SizedBox(height: 10),
            ],
            if (context.showNote) ...[
              TextFormField(
                key: ValueKey('note-${row.rowIndex}'),
                initialValue: row.note,
                enabled: enabled,
                decoration: _decoration(t.reviewFieldNote, ReviewField.note),
                onChanged: (v) => cubit.setNote(row.rowIndex, v),
              ),
              const SizedBox(height: 10),
            ],
            // each line can be moved to another day
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44)),
              onPressed: enabled ? () => _pickDate(buildContext) : null,
              icon: const Icon(Icons.event, size: 18),
              label: Text('${t.reviewFieldDate}: ${row.businessDate}'),
            ),
            // the vendor confirms each line: it is his notebook, and what is saved is what he sees
            if (row.selected && !row.isFaded) ...[
              const SizedBox(height: 10),
              if (row.confirmed)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 20, color: AppColors.income),
                    const SizedBox(width: 6),
                    Text(t.reviewConfirmed,
                        style: const TextStyle(
                            color: AppColors.income,
                            fontWeight: FontWeight.w600)),
                  ],
                )
              else
                FilledButton.icon(
                  onPressed: enabled && awaiting
                      ? () => cubit.confirm(row.rowIndex)
                      : null,
                  icon: const Icon(Icons.check),
                  label: Text(t.reviewConfirm),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext buildContext) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = DateTime.tryParse(row.businessDate) ?? today;
    final picked = await showDatePicker(
      context: buildContext,
      initialDate: current.isAfter(today) ? today : current,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today,
    );
    if (picked == null || !buildContext.mounted) return;
    final iso =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    buildContext.read<ReviewCubit>().setDate(row.rowIndex, iso);
  }
}

/// The destination of a line: cash income, expense, a customer's debt or a repayment. Chips, one tap to change.
class _KindBar extends StatelessWidget {
  const _KindBar({required this.row, required this.enabled});

  final ReviewRow row;
  final bool enabled;

  static const _kinds = ['payment', 'expense', 'debt', 'repayment'];

  static Color _color(String kind) => switch (kind) {
        'expense' => AppColors.expense,
        'debt' => AppColors.accent,
        'repayment' => AppColors.brand,
        _ => AppColors.income,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<ReviewCubit>();
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final k in _kinds)
          ChoiceChip(
            label: Text(k == 'payment' ? t.entryKindIncome : t.entryKind(k)),
            selected: row.kind == k,
            selectedColor: _color(k).withValues(alpha: 0.18),
            side: BorderSide(
                color: row.kind == k ? _color(k) : Colors.grey.shade300),
            labelStyle: TextStyle(
                color: row.kind == k ? _color(k) : null,
                fontWeight: row.kind == k ? FontWeight.w700 : null),
            visualDensity: VisualDensity.compact,
            onSelected: enabled ? (_) => cubit.setKind(row.rowIndex, k) : null,
          ),
      ],
    );
  }
}
