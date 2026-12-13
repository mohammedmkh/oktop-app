// Loose spelling for every search box and name comparison: Arabic is typed many ways, the person is the same.

/// أ/إ/آ = ا, ة = ه, ى/ئ = ي, ؤ = و; marks and the tatweel are dropped, Arabic digits read as Western ones.
String foldArabic(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp('[ىئی]'), 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll('ک', 'ك')
    .replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) => '${m[0]!.codeUnitAt(0) & 0xF}')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Does a person or a line answer to [query]? Every typed word is in the name, in any order («عبدالله» finds
/// «عبد الله»), or the typed number is part of the phone (0599… finds +970599…).
bool matchesSearch(String query, {required String name, String phone = ''}) {
  final q = foldArabic(query);
  if (q.isEmpty) return true;
  final n = foldArabic(name);
  if (q.split(' ').every(n.contains) ||
      n.replaceAll(' ', '').contains(q.replaceAll(' ', ''))) {
    return true;
  }
  if (!RegExp(r'^\+?[0-9 ]+$').hasMatch(q)) return false;
  final number =
      q.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0+'), '');
  return number.isNotEmpty &&
      foldArabic(phone).replaceAll(RegExp(r'\D'), '').contains(number);
}
