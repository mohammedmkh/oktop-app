import 'package:oktop_app/features/entries/domain/logic/note_suggester.dart';

/// A contact the phone already has, to reuse instead of creating a second one.
class KnownContact {
  const KnownContact({required this.id, required this.name, this.phone});

  final String id;
  final String name;
  final String? phone;
}

/// Finds the existing contact a typed name or phone points to (same phone digits, or the same name).
abstract class ContactMatcher {
  static String digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  /// Words many names share: matching one of them alone says nothing.
  static const _shared = {'ابو', 'ام', 'عبد', 'بن'};

  /// The customers close to what is typed, closest first. Spelled loosely (أ/إ/آ = ا, ة = ه, ى = ي): first those
  /// whose name or number holds the whole text, then those sharing its words (a word or its beginning).
  static List<KnownContact> similar(List<KnownContact> known, String query,
      {int limit = 20}) {
    List<String> words(String s) =>
        NoteSuggester.normalize(s.trim()).split(RegExp(r'\s+'));
    final typed = words(query);
    final text = typed.join(' ');
    if (text.isEmpty) return const [];
    final number = digits(query);
    final found = <(int, KnownContact)>[];
    for (final c in known) {
      final name = words(c.name);
      if (name.join(' ').contains(text) ||
          (number.isNotEmpty && digits(c.phone ?? '').contains(number))) {
        found.add((1000, c));
        continue;
      }
      var score = 0;
      var telling = false;
      for (final w in typed) {
        if (!name.any((n) => n.startsWith(w))) continue;
        score++;
        telling = telling || (w.length > 1 && !_shared.contains(w));
      }
      if (telling) found.add((score, c));
    }
    found.sort((a, b) =>
        a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2.name.compareTo(b.$2.name));
    return [for (final f in found.take(limit)) f.$2];
  }

  static KnownContact? find(List<KnownContact> known,
      {required String name, required String phone}) {
    final phoneKey = digits(phone);
    final nameKey = name.trim().toLowerCase();
    for (final c in known) {
      if ((phoneKey.isNotEmpty && digits(c.phone ?? '') == phoneKey) ||
          (nameKey.isNotEmpty && c.name.trim().toLowerCase() == nameKey)) {
        return c;
      }
    }
    return null;
  }
}
