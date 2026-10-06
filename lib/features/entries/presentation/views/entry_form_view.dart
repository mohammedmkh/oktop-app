import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/core/widgets/limit_reached_card.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Add an entry by hand (or edit one). The form is built from the ledger's columns: amount and date always, the
/// rest as the vendor set the ledger up, and the extra text columns.
class EntryFormView extends StatefulWidget {
  const EntryFormView({super.key});

  @override
  State<EntryFormView> createState() => _EntryFormViewState();
}

class _EntryFormViewState extends State<EntryFormView> {
  static const _maxDaysBack = 30;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  var _seeded = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Fill the text fields once the form knows its starting values (an entry being edited).
  void _seed(EntryFormState s) {
    if (_seeded || s.phase == EntryFormPhase.loading) return;
    _seeded = true;
    _name.text = s.name;
    _phone.text = s.phone;
    final ctx = s.context;
    if (s.amount != null && ctx != null) {
      _amount.text =
          Money.format(s.amount!, exponent: ctx.exponentOf(s.currency))
              .replaceAll(',', '');
    }
  }

  Future<void> _pickDate(EntryFormState s) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = DateTime.tryParse(s.date) ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(today) ? today : current,
      firstDate: today.subtract(const Duration(days: _maxDaysBack)),
      lastDate: today,
    );
    if (picked != null && mounted) {
      context.read<EntryFormCubit>().setDate(EntryFormCubit.iso(picked));
    }
  }

  Future<void> _pickTime(EntryFormState s) async {
    final t = s.time ?? DateTime.now();
    final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: t.hour, minute: t.minute));
    if (picked != null && mounted) {
      final now = DateTime.now();
      context.read<EntryFormCubit>().setTime(
          DateTime(now.year, now.month, now.day, picked.hour, picked.minute));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<EntryFormCubit, EntryFormState>(
      listenWhen: (a, b) => a.phase != b.phase || a.contactId != b.contactId,
      listener: (context, s) {
        _seed(s);
        if (s.contactId != null) {
          // a picked contact fills the name and the phone
          _name.text = s.name;
          _phone.text = s.phone;
        }
        if (s.phase == EntryFormPhase.saved) {
          context
              .read<SyncCubit>()
              .syncSoon(); // sent after the calm wait (the operator sets it)
          context.pop();
        }
      },
      builder: (context, s) {
        final ctx = s.context;
        final title = s.isEditing
            ? t.entryEditTitle
            : switch (s.entryKind) {
                'repayment' => t.entryNewRepayment,
                'debt' => t.entryNewDebt,
                'expense' => t.entryNewExpenseTitle,
                _ => t.entryNewIncome,
              };
        if (ctx == null) {
          return Scaffold(
              appBar: AppBar(title: Text(title)),
              body: const Center(child: CircularProgressIndicator()));
        }
        _seed(s);
        final cubit = context.read<EntryFormCubit>();
        final busy = s.phase == EntryFormPhase.saving;
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // the amount first, big: it is what the vendor came to type
                      TextField(
                        controller: _amount,
                        enabled: !busy,
                        autofocus: !s.isEditing,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          labelText:
                              ctx.column('amount')?.label ?? t.entryAmountLabel,
                          suffixText: s.currency,
                        ),
                        onChanged: cubit.setAmountText,
                      ),
                      // two or more currencies: a light choice; one currency shows nothing
                      if (ctx.currencies.length > 1 ||
                          (ctx.currencies.isNotEmpty &&
                              !ctx.currencies.any((c) => c.code == s.currency))) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final c in {
                              ...ctx.currencies.map((c) => c.code),
                              s.currency,
                            })
                              ChoiceChip(
                                label: Text(c),
                                selected: c == s.currency,
                                onSelected:
                                    busy ? null : (_) => cubit.setCurrency(c),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (s.needsCustomer && !s.isEditing)
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment(
                                value: 'debt', label: Text(t.entryKindDebt)),
                            ButtonSegment(
                                value: 'repayment',
                                label: Text(t.entryKindRepayment)),
                          ],
                          selected: {s.entryKind},
                          onSelectionChanged:
                              busy ? null : (v) => cubit.setEntryKind(v.first),
                        ),
                      if (s.needsCustomer && !s.isEditing) const SizedBox(height: 12),
                      if (s.isExpense)
                        ..._expenseFields(context, s, ctx, busy)
                      else
                        for (final column in ctx.columns)
                          ..._field(context, s, ctx, column, busy),
                      if (!s.needsCustomer && !s.isExpense) ...[
                        DropdownButtonFormField<String>(
                          initialValue: s.status,
                          decoration:
                              InputDecoration(labelText: t.reviewFieldStatus),
                          items: [
                            DropdownMenuItem(
                                value: 'confirmed',
                                child: Text(t.reviewStatusConfirmed)),
                            DropdownMenuItem(
                                value: 'unverified',
                                child: Text(t.reviewStatusUnverified)),
                            DropdownMenuItem(
                                value: 'debt', child: Text(t.reviewStatusDebt)),
                          ],
                          // an entry's status is changed from its details once it exists
                          onChanged: busy || s.isEditing
                              ? null
                              : (v) => v == null ? null : cubit.setStatus(v),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 4),
                      if (s.limitInfo != null)
                        LimitReachedCard(info: s.limitInfo!)
                      else if (s.failureCode != null)
                        Text(t.failureText(Failure(code: s.failureCode!)),
                            style: TextStyle(color: theme.colorScheme.error)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: s.canSubmit ? cubit.submit : null,
                    child: busy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(t.entrySave),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// An expense is the amount and what it was: a date (today) and a note, nothing else.
  List<Widget> _expenseFields(
      BuildContext context, EntryFormState s, EntryFormContext ctx, bool busy) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<EntryFormCubit>();
    return [
      TextFormField(
        initialValue: s.note,
        enabled: !busy,
        maxLength: maxFieldText,
        buildCounter: (_,
                {required currentLength, required isFocused, maxLength}) =>
            null,
        decoration: InputDecoration(labelText: t.entryNoteHint),
        onChanged: cubit.setNote,
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppTheme.buttonHeight)),
        onPressed: busy ? null : () => _pickDate(s),
        icon: const Icon(Icons.event),
        label: Text('${ctx.column('date')?.label ?? t.entryDateLabel}: ${s.date}'),
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _field(BuildContext context, EntryFormState s,
      EntryFormContext ctx, FormColumn c, bool busy) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<EntryFormCubit>();
    const gap = SizedBox(height: 12);
    switch (c.systemKey) {
      case 'amount':
        return const []; // shown at the top
      case 'date':
        return [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppTheme.buttonHeight)),
            onPressed: busy ? null : () => _pickDate(s),
            icon: const Icon(Icons.event),
            label: Text('${c.label}: ${s.date}'),
          ),
          if (ctx.showTime && !s.isEditing) ...[
            gap,
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppTheme.buttonHeight)),
              onPressed: busy ? null : () => _pickTime(s),
              icon: const Icon(Icons.schedule),
              label: Text(
                  '${t.entryTime}: ${s.time == null ? '--:--' : '${s.time!.hour.toString().padLeft(2, '0')}:${s.time!.minute.toString().padLeft(2, '0')}'}'),
            ),
          ],
          gap,
        ];
      case 'name':
        return [
          TextField(
            controller: _name,
            enabled: !busy,
            decoration: InputDecoration(
                labelText: s.needsCustomer ? t.reviewFieldCustomer : c.label),
            onChanged: cubit.setName,
          ),
          // existing contacts that match what is typed
          if (s.suggestions.isNotEmpty && s.contactId == null)
            Card(
              margin: const EdgeInsets.only(top: 4),
              child: Column(
                children: [
                  for (final k in s.suggestions)
                    ListTile(
                      dense: true,
                      title: Text(k.name),
                      subtitle: (k.phone ?? '').isEmpty ? null : Text(k.phone!),
                      onTap: () => cubit.pickContact(k),
                    ),
                ],
              ),
            ),
          gap,
        ];
      case 'phone':
        return [
          TextField(
            controller: _phone,
            enabled: !busy,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: c.label),
            onChanged: cubit.setPhone,
          ),
          gap,
        ];
      case 'channel':
        if (s.needsCustomer) return const [];
        return [
          DropdownButtonFormField<String?>(
            initialValue: ctx.channels.any((k) => k.id == s.channelId)
                ? s.channelId
                : null,
            decoration: InputDecoration(labelText: c.label),
            items: [
              DropdownMenuItem<String?>(
                  value: null, child: Text(t.reviewNoChannel)),
              for (final k in ctx.channels)
                DropdownMenuItem<String?>(value: k.id, child: Text(k.label)),
            ],
            onChanged: busy ? null : cubit.setChannel,
          ),
          gap,
        ];
      case 'note':
        return [
          TextFormField(
            initialValue: s.note,
            enabled: !busy,
            maxLength: maxFieldText,
            buildCounter: (_,
                    {required currentLength, required isFocused, maxLength}) =>
                null,
            decoration: InputDecoration(labelText: c.label),
            onChanged: cubit.setNote,
          ),
          gap,
        ];
      default:
        // an extra text column of this vendor
        return [
          TextFormField(
            initialValue: s.fields[c.key] ?? '',
            enabled: !busy,
            maxLength: maxFieldText,
            buildCounter: (_,
                    {required currentLength, required isFocused, maxLength}) =>
                null,
            decoration: InputDecoration(labelText: c.label),
            onChanged: (v) => cubit.setField(c.key, v),
          ),
          gap,
        ];
    }
  }
}
