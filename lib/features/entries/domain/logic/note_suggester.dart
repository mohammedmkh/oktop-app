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

  /// Spellings of one note: spacing, the loose letters, and «و» written apart or joined.
  static String key(String note) => normalize(note.trim())
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAllMapped(RegExp('(^| )و '), (m) => '${m[1]}و');

  /// The notes to offer, from the written ones [newestFirst]: close spellings are one note, shown as it was last
  /// written; the most written first, then the latest.
  static List<String> rank(List<String> newestFirst) {
    final latest = <String, String>{};
    final counts = <String, int>{};
    for (final n in newestFirst) {
      final k = key(n);
      latest.putIfAbsent(k, () => n.trim());
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final keys = latest.keys.toList();
    final order = List.generate(keys.length, (i) => i)
      ..sort((a, b) {
        final byCount = counts[keys[b]]!.compareTo(counts[keys[a]]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return [for (final i in order.take(maxHistory)) latest[keys[i]]!];
  }

  static List<String> _words(String typed) => normalize(typed)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// The [history] phrases that match [typed], in the history's order. The note already typed in full is left out.
  static List<String> filter(List<String> history, String typed) {
    final words = _words(typed);
    final whole = key(typed);
    return [
      for (final p in history)
        if (key(p) != whole &&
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
        // «شوك» also finds «وشوكلاتة»
        final word = m.group(0)!;
        final skip = word.startsWith(w) ? 0 : 1;
        final matches =
            skip == 0 || (word.startsWith('و') && word.startsWith(w, 1));
        if (matches && !found.any((f) => f.$1 == m.start + skip)) {
          found.add((m.start + skip, m.start + skip + w.length));
          break;
        }
      }
    }
    return found;
  }
}
