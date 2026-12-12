import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/entries/domain/logic/note_suggester.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The vendor's past notes under a note field, filtered by what is typed. Many of them scroll inside a fixed height, with «more» under them.
/// Nothing shows until the vendor has written a note.
class NoteSuggestions extends StatefulWidget {
  const NoteSuggestions(
      {super.key,
      required this.history,
      required this.text,
      required this.onPick});

  final List<String> history;
  final String text;
  final ValueChanged<String> onPick;

  @override
  State<NoteSuggestions> createState() => _NoteSuggestionsState();
}

class _NoteSuggestionsState extends State<NoteSuggestions> {
  static const _maxHeight = 186.0;
  var _more = false;

  bool _onMetrics(ScrollMetricsNotification n) {
    _setMore(n.metrics);
    return false;
  }

  bool _onScroll(ScrollNotification n) {
    _setMore(n.metrics);
    return false;
  }

  void _setMore(ScrollMetrics m) {
    final more = m.pixels < m.maxScrollExtent - 4;
    if (more != _more) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.history.isEmpty) return const SizedBox.shrink();
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final found = NoteSuggester.filter(widget.history, widget.text);
    final small = theme.textTheme.bodySmall?.copyWith(color: AppColors.ink3);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Icon(Icons.history, size: 16, color: AppColors.ink3),
            const SizedBox(width: 6),
            Text(t.noteSuggestionsLabel, style: small),
          ]),
          const SizedBox(height: 8),
          if (found.isEmpty)
            Text(t.noteSuggestionsNone, style: small)
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _maxHeight),
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _onMetrics,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: Scrollbar(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final p in found) _phrase(context, p),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (found.isNotEmpty && _more)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('⌄ ${t.noteSuggestionsMore}',
                  textAlign: TextAlign.center, style: small),
            ),
        ],
      ),
    );
  }

  Widget _phrase(BuildContext context, String p) {
    final style = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: AppColors.brandDark);
    final marks = NoteSuggester.highlights(p, widget.text)
      ..sort((a, b) => a.$1.compareTo(b.$1));
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in marks) {
      if (start > at) spans.add(TextSpan(text: p.substring(at, start)));
      spans.add(TextSpan(
          text: p.substring(start, end),
          style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
              backgroundColor: AppColors.accentSoft)));
      at = end;
    }
    if (at < p.length) spans.add(TextSpan(text: p.substring(at)));
    return Material(
      color: AppColors.brandSoft,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => widget.onPick(p),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text.rich(TextSpan(style: style, children: spans)),
        ),
      ),
    );
  }
}
