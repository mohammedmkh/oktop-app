/// The vendor's own past notes offered back while a note is typed. Nothing is preset: the list grows from what the
/// vendor writes. A phrase matches when every typed word starts one of its words, anywhere in it, spelled loosely
/// (أ/إ/آ = ا, ة = ه, ى = ي).
abstract class NoteSuggester {
  /// How many past notes the phone offers, the most used first.
  static const maxHistory = 200;

  /// One character for one character, so a match's offsets are the same in the shown text.
  static String normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');

  static List<String> _words(String typed) => normalize(typed)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// The [history] phrases that match [typed], in the history's order. The note already typed in full is left out.
  static List<String> filter(List<String> history, String typed) {
    final words = _words(typed);
    final whole = normalize(typed.trim());
    return [
      for (final p in history)
        if (normalize(p) != whole &&
            (words.isEmpty || highlights(p, typed).length >= words.length))
          p
    ];
  }

  /// Where [phrase] matches [typed]: one `(start, end)` per typed word that starts one of its words.
  static List<(int, int)> highlights(String phrase, String typed) {
    final words = _words(typed);
    final norm = normalize(phrase);
    final found = <(int, int)>[];
    for (final w in words) {
      for (final m in RegExp(r'\S+').allMatches(norm)) {
        if (m.group(0)!.startsWith(w) && !found.any((f) => f.$1 == m.start)) {
          found.add((m.start, m.start + w.length));
          break;
        }
      }
    }
    return found;
  }
}
