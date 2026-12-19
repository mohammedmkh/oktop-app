import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/calculator.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/calculator_pad.dart';
import 'package:oktop_app/core/widgets/limit_reached_card.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';
import 'package:oktop_app/features/entries/presentation/widgets/note_suggestions.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Recording an amount the quick way: a big figure typed on a keypad with a calculator (`12 + 8.5 + 25`), the kind as two
/// tabs, and the date, currency and note one tap away. For a person (a customer or a trader) or for the cash book.
class QuickEntryView extends StatefulWidget {
  const QuickEntryView(
      {super.key,
      this.trader = false,
      this.balances,
      this.monthTaken = 0,
      this.monthLimit = 0});

  /// What this customer took on credit this calendar month and the monthly limit, in the business currency (minor
  /// units; no limit = 0): a debt that reaches the limit shows a red warning, and is still saved.
  final int monthTaken;
  final int monthLimit;

  /// The person is a trader: «اشتريت منه» / «دفعت له» in place of «أخذ بالدين» / «سدّد».
  final bool trader;

  /// What the person owes now, per currency (minor units), to show what it will become; `null` for the cash book.
  final Map<String, int>? balances;

  /// `ILS:6000,USD:1000` → {ILS: 6000, USD: 1000}; a malformed part is skipped.
  static Map<String, int> parseBalances(String? raw) => {
        for (final part in (raw ?? '').split(','))
          if (part.split(':').length == 2 &&
              int.tryParse(part.split(':')[1]) != null)
            part.split(':')[0]: int.parse(part.split(':')[1])
      };

  @override
  State<QuickEntryView> createState() => _QuickEntryViewState();
}

class _QuickEntryViewState extends State<QuickEntryView> {
  var _expression = '';
  var _seeded = false;

  void _key(String k, EntryFormState s) {
    final exponent = s.context?.exponentOf(s.currency) ?? 2;
    var e = _expression;
    if (k == '⌫') {
      e = e.isEmpty ? e : e.substring(0, e.length - 1);
    } else if (Calculator.ops.contains(k)) {
      if (e.isEmpty) return;
      // a second operator in a row replaces the first
      e = Calculator.ops.contains(e[e.length - 1])
          ? '${e.substring(0, e.length - 1)}$k'
          : '$e$k';
    } else if (k == '.') {
      final last = Calculator.tokenize(e).lastOrNull ?? '';
      if (exponent == 0 || last.contains('.')) return;
      e = (last.isEmpty || Calculator.ops.contains(last)) ? '${e}0.' : '$e.';
    } else {
      final last = Calculator.tokenize(e).lastOrNull ?? '';
      final dot = last.indexOf('.');
      if (dot >= 0 && last.length - dot - 1 >= exponent) return;
      if (last.replaceAll('.', '').length >= 9) return;
      e = '$e$k';
    }
    setState(() => _expression = e);
    final total = Calculator.evaluate(e, exponent: exponent);
    context.read<EntryFormCubit>().setAmountText(total == null
        ? ''
        : Money.format(total, exponent: exponent).replaceAll(',', ''));
  }

  /// A full repayment opens with its amount.
  void _seed(EntryFormState s) {
    if (_seeded || s.context == null) return;
    _seeded = true;
    if (s.amount != null) {
      _expression =
          Money.format(s.amount!, exponent: s.context!.exponentOf(s.currency))
              .replaceAll(',', '');
    }
  }

  Future<void> _pickDate(EntryFormState s) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(s.date) ?? today,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today,
    );
    if (picked != null && mounted) {
      context.read<EntryFormCubit>().setDate(EntryFormCubit.iso(picked));
    }
  }

  Future<void> _editNote(EntryFormState s) async {
    final t = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: s.note);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.quickNote),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 200,
                decoration: InputDecoration(hintText: t.entryNoteHint),
              ),
              // the vendor's past notes, filtered as the note is typed
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => NoteSuggestions(
                  history: s.noteHistory,
                  text: value.text,
                  onPick: (p) => controller.value = TextEditingValue(
                      text: p,
                      selection: TextSelection.collapsed(offset: p.length)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.quickCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(t.quickDone)),
        ],
      ),
    );
    controller.dispose();
    if (note != null && mounted) context.read<EntryFormCubit>().setNote(note);
  }

  /// The day's rate of a foreign currency, typed once and offered again next time.
  Future<void> _editRate(EntryFormState s) async {
    final t = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: s.rate);
    final rate = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            t.quickRateTitle(s.currency, Money.symbol(s.context!.currency))),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: t.quickRateHint),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.quickCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(t.quickDone)),
        ],
      ),
    );
    controller.dispose();
    if (rate != null && mounted) context.read<EntryFormCubit>().setRate(rate);
  }

  /// The two kinds this screen switches between, and the words of each.
  List<(String, String)> _kinds(AppLocalizations t, EntryFormState s) {
    if (s.needsCustomer) {
      return widget.trader
          ? [('debt', t.traderBought), ('repayment', t.traderPaid)]
          : [('debt', t.customerTook), ('repayment', t.customerPaid)];
    }
    return [('payment', t.cashAddIncome), ('expense', t.cashAddExpense)];
  }

  /// What the customer's month would add up to with this debt, when that reaches the limit; `null` otherwise (no limit, not
  /// a customer's debt, another currency than the business's, or still under it).
  int? _overLimit(EntryFormState s, int? total) {
    final ctx = s.context;
    if (widget.monthLimit <= 0 ||
        widget.trader ||
        ctx == null ||
        total == null ||
        s.entryKind != 'debt' ||
        s.currency != ctx.currency) {
      return null;
    }
    final after = widget.monthTaken + total;
    return after >= widget.monthLimit ? after : null;
  }

  /// Red for money that leaves or a debt outside, green for money in, amber for a purchase on credit.
  Color _color(EntryFormState s) => switch (s.entryKind) {
        'debt' => widget.trader ? AppColors.payable : AppColors.expense,
        'repayment' => widget.trader ? AppColors.expense : AppColors.income,
        'expense' => AppColors.expense,
        _ => AppColors.income,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<EntryFormCubit, EntryFormState>(
      listenWhen: (a, b) => a.phase != b.phase,
      listener: (context, s) {
        if (s.phase == EntryFormPhase.saved) {
          context.read<SyncCubit>().syncSoon();
          context.pop();
        }
      },
      builder: (context, s) {
        final ctx = s.context;
        if (ctx == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        _seed(s);
        final cubit = context.read<EntryFormCubit>();
        final busy = s.phase == EntryFormPhase.saving;
        final exponent = ctx.exponentOf(s.currency);
        final color = _color(s);
        final kinds = _kinds(t, s);
        final label = kinds
            .firstWhere((k) => k.$1 == s.entryKind, orElse: () => kinds.first)
            .$2;
        final total = s.amount;
        // the balance in the currency picked on this screen; none in it yet is zero, never another currency's
        final balance = widget.balances == null
            ? null
            : (widget.balances![s.currency] ?? 0);
        int? after;
        if (balance != null && total != null && s.needsCustomer) {
          after = s.entryKind == 'debt' ? balance + total : balance - total;
        }
        return Scaffold(
          backgroundColor: AppColors.paper,
          body: SafeArea(
            child: Column(
              children: [
                // a round back, the person (or the kind) and what they owe now
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.paperCard,
                        shape: const CircleBorder(
                            side: BorderSide(color: AppColors.paperLine)),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.pop(),
                          child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(Icons.arrow_back_rounded,
                                  size: 19, color: AppColors.ink2)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                s.needsCustomer && s.name.isNotEmpty
                                    ? s.name
                                    : label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w700)),
                            if (balance != null && s.needsCustomer)
                              Text(
                                  '${widget.trader ? t.traderOwedNow : t.customerOwesNow} ${Money.show(balance, exponent: exponent, currency: s.currency)}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.ink3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // the kind, as two tabs
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      color: AppColors.paperField,
                      borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      for (final k in kinds)
                        Expanded(
                          child: GestureDetector(
                            onTap: busy ? null : () => cubit.setEntryKind(k.$1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: s.entryKind == k.$1
                                    ? color
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Text(k.$2,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: s.entryKind == k.$1
                                          ? Colors.white
                                          : AppColors.ink3)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _expression.isEmpty ? '0' : _expression,
                              style: TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w700,
                                  color: _expression.isEmpty
                                      ? AppColors.ink3
                                      : AppColors.heroEnd),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        [
                          if (Calculator.hasOperator(_expression) &&
                              total != null)
                            '= ${Money.show(total, exponent: exponent, currency: s.currency)}'
                          else
                            Money.symbol(s.currency),
                          if (after != null)
                            '${widget.trader ? t.traderWillOwe : t.customerWillOwe} ${Money.show(after, exponent: exponent, currency: s.currency)}',
                        ].join('  ·  '),
                        style: const TextStyle(
                            color: AppColors.ink3,
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                      // a debt that reaches this month's limit: a warning, never a refusal
                      if (_overLimit(s, total) case final over?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: AppColors.expenseSoft,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                const Text('⚠ ',
                                    style: TextStyle(color: AppColors.expense)),
                                Expanded(
                                  child: Text(
                                      t.debtLimitWarn(
                                          s.name,
                                          Money.show(over,
                                              exponent: exponent,
                                              currency: s.currency),
                                          Money.show(widget.monthLimit,
                                              exponent: exponent,
                                              currency: s.currency),
                                          (over * 100 / widget.monthLimit)
                                              .floor()),
                                      style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.expense)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (s.limitInfo != null)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: LimitReachedCard(info: s.limitInfo!),
                        )
                      else if (s.failureCode != null)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                              t.failureText(Failure(code: s.failureCode!)),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.expense)),
                        ),
                    ],
                  ),
                ),
                // date, currency, note
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _Chip(
                          icon: Icons.event_outlined,
                          text: s.date == EntryFormCubit.iso(DateTime.now())
                              ? t.quickToday
                              : s.date,
                          onTap: busy ? null : () => _pickDate(s)),
                      for (final c in {
                        ...ctx.currencies.map((c) => c.code),
                        s.currency
                      })
                        if (ctx.currencies.length > 1 || c != s.currency)
                          _Chip(
                              icon: Icons.payments_outlined,
                              text: '${Money.symbol(c)} $c',
                              selected: c == s.currency,
                              onTap: busy
                                  ? null
                                  : () {
                                      cubit.setCurrency(c);
                                      setState(() => _expression = '');
                                      cubit.setAmountText('');
                                    }),
                      _Chip(
                          icon: Icons.notes,
                          text: s.note.isEmpty ? t.quickNote : s.note,
                          onTap: busy ? null : () => _editNote(s)),
                      if (s.needsRate)
                        _Chip(
                            icon: Icons.currency_exchange,
                            text: s.rateValid
                                ? t.quickRate(Money.symbol(s.currency), s.rate)
                                : t.quickRateMissing,
                            selected: !s.rateValid,
                            onTap: busy ? null : () => _editRate(s)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
                  child: Column(
                    children: [
                      CalculatorPad(enabled: !busy, onKey: (k) => _key(k, s)),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: AppColors.deep,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700),
                              minimumSize: const Size.fromHeight(50)),
                          onPressed: s.canSubmit ? cubit.submit : null,
                          child: busy
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white))
                              : Text(total == null
                                  ? t.entrySave
                                  : '${t.entrySave} · $label ${Money.show(total, exponent: exponent, currency: s.currency)}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(
      {required this.icon,
      required this.text,
      this.onTap,
      this.selected = false});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: selected ? AppColors.deepSoft : AppColors.paperCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
                color: selected ? AppColors.deep : AppColors.paperLine)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: AppColors.deep),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.ink)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
