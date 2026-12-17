import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
import 'package:oktop_app/features/entries/presentation/widgets/note_suggestions.dart';
import 'package:oktop_app/features/voice_entry/domain/logic/sentence_parser.dart';
import 'package:oktop_app/features/voice_entry/presentation/cubit/sentence_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Writing an entry as a sentence: the vendor types it, the phone reads it with no connection and shows what it understood,
/// and nothing is saved until «تأكيد وحفظ».
class SentenceSheet extends StatefulWidget {
  const SentenceSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => BlocProvider(
          create: (_) => getIt<SentenceCubit>()..load(),
          child: const SentenceSheet(),
        ),
      );

  @override
  State<SentenceSheet> createState() => _SentenceSheetState();
}

class _SentenceSheetState extends State<SentenceSheet> {
  final _text = TextEditingController();
  final _speech = SpeechToText();
  var _listening = false;

  /// The phone's own recognizer: offline when the Arabic pack is installed, the network otherwise. The words land in the
  /// box and are read like a typed sentence; nothing is saved before the vendor confirms.
  Future<void> _mic() async {
    final t = AppLocalizations.of(context)!;
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    await _speech.cancel();
    final ok = await _speech.initialize(
      onError: (e) {
        if (!mounted) return;
        setState(() => _listening = false);
        // say why, instead of staying silent: no connection and no offline Arabic pack, or nothing was heard
        final heardNothing = e.errorMsg == 'error_no_match' ||
            e.errorMsg == 'error_speech_timeout';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(heardNothing ? t.voiceMicNoSpeech : t.voiceMicNeedsNet)));
      },
      onStatus: (s) {
        if (mounted && (s == 'done' || s == 'notListening')) {
          setState(() => _listening = false);
        }
      },
    );
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.voiceMicOff)));
      }
      return;
    }
    final ar = (await _speech.locales())
        .where((l) => l.localeId.toLowerCase().startsWith('ar'))
        .toList();
    // a Levantine voice first, then any Arabic
    final locale = ar
            .where((l) => RegExp('_(PS|JO|SY|LB|IL)\$', caseSensitive: false)
                .hasMatch(l.localeId))
            .firstOrNull ??
        ar.firstOrNull;
    if (!mounted) return;
    setState(() => _listening = true);
    await _speech.listen(
      onResult: (r) {
        _text.text = r.recognizedWords;
        if (r.finalResult) {
          setState(() => _listening = false);
          _read();
        }
      },
      listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          localeId: locale?.localeId,
          listenFor: const Duration(seconds: 25),
          pauseFor: const Duration(seconds: 3)),
    );
  }

  @override
  void dispose() {
    _speech.cancel();
    _text.dispose();
    super.dispose();
  }

  void _read() {
    if (_text.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    context.read<SentenceCubit>().readText(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<SentenceCubit, SentenceState>(
      listener: (context, s) {
        if (s.saved) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(t.voiceSaved)));
        }
      },
      builder: (context, s) {
        final cubit = context.read<SentenceCubit>();
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.read ? t.voiceHeard : t.voiceTitle,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (!s.read) ...[
                  TextField(
                    controller: _text,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _read(),
                    decoration: InputDecoration(
                      hintText:
                          _listening ? t.voiceListening : t.voiceInputHint,
                      suffixIcon: IconButton(
                        tooltip: t.voiceMicTap,
                        onPressed: _mic,
                        icon: Icon(_listening ? Icons.stop_circle : Icons.mic,
                            color: _listening
                                ? AppColors.expense
                                : AppColors.brand),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(color: AppColors.line)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _read, child: Text(t.voiceRead)),
                ] else ...[
                  if (s.lines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(t.voiceNothing,
                          style: const TextStyle(color: AppColors.ink2)),
                    ),
                  if (s.heard.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(t.voiceHeardQuote(s.heard),
                          style: const TextStyle(color: AppColors.ink2)),
                    ),
                  for (var i = 0; i < s.lines.length; i++)
                    _LineCard(index: i, line: s.lines[i]),
                  if (s.failure != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(t.failureText(s.failure!),
                          style: const TextStyle(color: AppColors.expense)),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                            onPressed: cubit.again,
                            child: Text(t.voiceEditText)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                            onPressed: s.canSave ? cubit.save : null,
                            child: s.saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : Text(t.voiceSave)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.index, required this.line});

  final int index;
  final SentenceLine line;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<SentenceCubit>();
    final e = line.entry;
    final kind = line.kind;
    final (bg, edge) = switch (kind) {
      SpokenKind.customerDebt => (AppColors.tintRed, AppColors.tintRedEdge),
      SpokenKind.traderPurchase => (
          AppColors.tintAmber,
          AppColors.tintAmberEdge
        ),
      SpokenKind.expense => (AppColors.tintRed, AppColors.tintRedEdge),
      _ => (AppColors.tintGreen, AppColors.tintGreenEdge),
    };
    final label = kind == null ? '' : _kindLabel(t, kind);
    final person = line.person;
    final bal = cubit.balances(line);
    final needsPerson =
        kind != null && kind != SpokenKind.expense && kind != SpokenKind.income;
    final shownName = person?.name ?? (line.isNew ? line.name : '');
    final note = line.note ?? e.note;
    final date = line.date ?? cubit.today;
    return TintCard(
      color: bg,
      edge: edge,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (shownName.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: CircleAvatar(
                      radius: 17,
                      backgroundColor: Colors.white,
                      child: Text(shownName.characters.first,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.brand))),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shownName.isEmpty ? label : shownName,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    if (person != null)
                      Text(
                          t.voiceInBook(
                              person.isTrader ? t.kindTrader : t.kindCustomer),
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.ink2))
                    else if (line.isNew)
                      Text(t.voiceNewPerson,
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.payable)),
                  ],
                ),
              ),
              IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => cubit.remove(index),
                  icon:
                      const Icon(Icons.close, size: 18, color: AppColors.ink3)),
            ],
          ),
          if (label.isNotEmpty && shownName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(label,
                  style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
            ),
          if (e.hundredths != null)
            Text(
                Money.show(cubit.minorOf(line),
                    exponent: cubit.exponentOf(cubit.currencyOf(line)),
                    currency: cubit.currencyOf(line)),
                style: const TextStyle(
                    fontSize: 30, fontWeight: FontWeight.w700, height: 1.3))
          else
            Text(t.voiceNoAmount,
                style: const TextStyle(color: AppColors.expense)),
          if (bal != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  '${t.voiceBalanceNow} ${Money.show(bal.now, exponent: bal.exponent, currency: bal.currency)} · ${t.voiceBalanceAfter} ${Money.show(bal.after, exponent: bal.exponent, currency: bal.currency)}',
                  style:
                      const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
            ),
          if (line.entry.kind == null && e.hundredths != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.voiceWhatHappened,
                      style: const TextStyle(color: AppColors.ink2)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final k in _kindChoices(person))
                        ChoiceChip(
                          label: Text(_kindLabel(t, k)),
                          selected: line.kind == k,
                          onSelected: (_) => cubit.setKind(index, k),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          if (line.isNew) ...[
            const SizedBox(height: 10),
            TextFormField(
              key: ValueKey('new-name-$index'),
              initialValue: line.name,
              onChanged: (v) => cubit.setNewName(index, v),
              decoration: InputDecoration(
                  isDense: true,
                  labelText: t.voiceNewName,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.line))),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(t.kindCustomer)),
                ButtonSegment(value: true, label: Text(t.kindTrader)),
              ],
              selected: {line.newIsTrader},
              onSelectionChanged: (v) => cubit.setAsTrader(index, v.first),
            ),
          ],
          if (needsPerson && person == null && e.candidates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.voiceWhich(e.nameWords),
                      style: const TextStyle(color: AppColors.ink2)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final p in e.candidates)
                        ActionChip(
                            label: Text(p.name),
                            onPressed: () => cubit.pick(index, p)),
                    ],
                  ),
                ],
              ),
            ),
          if (needsPerson &&
              person == null &&
              !line.isNew &&
              e.candidates.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(t.voiceNoPerson,
                  style: const TextStyle(color: AppColors.expense)),
            ),
          const SizedBox(height: 6),
          _FieldRow(
            label: t.voiceFieldDate,
            value: () {
              final full = MaterialLocalizations.of(context)
                  .formatFullDate(DateTime.tryParse(date) ?? DateTime.now());
              return date == cubit.today ? '${t.voiceToday} · $full' : full;
            }(),
            action: t.voiceChange,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(date) ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                cubit.setDate(index,
                    '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}');
              }
            },
          ),
          _FieldRow(
            label: t.voiceFieldNote,
            value: note.isEmpty ? t.voiceNoNote : note,
            muted: note.isEmpty,
            action: note.isEmpty ? t.voiceAddNote : t.voiceChange,
            onTap: () async {
              final c = TextEditingController(text: note);
              final history = await cubit.noteHistory(line);
              if (!context.mounted) return;
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(t.voiceFieldNote),
                  content: SingleChildScrollView(
                    child: StatefulBuilder(
                      builder: (ctx, setInner) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                              controller: c,
                              autofocus: true,
                              onChanged: (_) => setInner(() {})),
                          NoteSuggestions(
                              history: history,
                              text: c.text,
                              onPick: (v) => setInner(() {
                                    c.text = v;
                                    c.selection = TextSelection.collapsed(
                                        offset: v.length);
                                  })),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(t.voiceDone)),
                  ],
                ),
              );
              if (ok == true) cubit.setNote(index, c.text.trim());
              c.dispose();
            },
          ),
        ],
      ),
    );
  }
}

String _kindLabel(AppLocalizations t, SpokenKind k) => switch (k) {
      SpokenKind.customerDebt => t.voiceKindCustomerDebt,
      SpokenKind.customerRepayment => t.voiceKindCustomerRepaid,
      SpokenKind.traderPurchase => t.voiceKindTraderBought,
      SpokenKind.traderPayment => t.voiceKindTraderPaid,
      SpokenKind.expense => t.voiceKindExpense,
      SpokenKind.income => t.voiceKindIncome,
    };

/// What the vendor may choose when the sentence had no verb: the two that fit a person of the book, or all of them.
List<SpokenKind> _kindChoices(SpokenPerson? p) => p == null
    ? SpokenKind.values
    : p.isTrader
        ? const [SpokenKind.traderPurchase, SpokenKind.traderPayment]
        : const [SpokenKind.customerDebt, SpokenKind.customerRepayment];

/// A label, its value and a small action («التاريخ · اليوم · تغيير»), the way the confirmation card of the mockup lists them.
class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    required this.action,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final String value;
  final String action;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
                width: 64,
                child: Text(label,
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.ink2))),
            Expanded(
                child: Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        color: muted ? AppColors.ink3 : AppColors.ink))),
            Text(action,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brand)),
          ],
        ),
      ),
    );
  }
}
