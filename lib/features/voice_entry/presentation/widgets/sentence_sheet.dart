import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/core/widgets/tint_card.dart';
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
    final ok = await _speech.initialize(
      onError: (_) {
        if (mounted) setState(() => _listening = false);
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
    final kind = e.kind;
    final (bg, edge) = switch (kind) {
      SpokenKind.customerDebt => (AppColors.tintRed, AppColors.tintRedEdge),
      SpokenKind.traderPurchase => (
          AppColors.tintAmber,
          AppColors.tintAmberEdge
        ),
      SpokenKind.expense => (AppColors.tintRed, AppColors.tintRedEdge),
      _ => (AppColors.tintGreen, AppColors.tintGreenEdge),
    };
    final label = switch (kind) {
      SpokenKind.customerDebt => t.voiceKindCustomerDebt,
      SpokenKind.customerRepayment => t.voiceKindCustomerRepaid,
      SpokenKind.traderPurchase => t.voiceKindTraderBought,
      SpokenKind.traderPayment => t.voiceKindTraderPaid,
      SpokenKind.expense => t.voiceKindExpense,
      SpokenKind.income => t.voiceKindIncome,
      null => '',
    };
    final person = line.person;
    final bal = cubit.balances(line);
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
              Expanded(
                child: Text(
                    [
                      label,
                      if (person != null) person.name,
                    ].where((x) => x.isNotEmpty).join(' · '),
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => cubit.remove(index),
                  icon:
                      const Icon(Icons.close, size: 18, color: AppColors.ink3)),
            ],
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
          if (e.note.isNotEmpty &&
              person == null &&
              e.candidates.isEmpty &&
              (kind == SpokenKind.expense || kind == SpokenKind.income))
            Text(e.note, style: const TextStyle(color: AppColors.ink2)),
          if (bal != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  '${t.voiceBalanceNow} ${Money.show(bal.now, exponent: bal.exponent, currency: bal.currency)} · ${t.voiceBalanceAfter} ${Money.show(bal.after, exponent: bal.exponent, currency: bal.currency)}',
                  style:
                      const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
            ),
          if (kind != null &&
              kind != SpokenKind.expense &&
              kind != SpokenKind.income &&
              person == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: e.candidates.isNotEmpty
                  ? Column(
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
                    )
                  : Text(
                      e.nameWords.isEmpty
                          ? t.voiceNoPerson
                          : t.voiceUnknownPerson(e.nameWords),
                      style: const TextStyle(color: AppColors.expense)),
            ),
        ],
      ),
    );
  }
}
