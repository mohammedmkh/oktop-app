import 'package:oktop_app/core/utils/arabic_search.dart';

/// Reads an amount out of Arabic words or digits, with no connection: «30», «٣٠», «8.5», «مية», «ميتين وخمسين», «ثلاثمية»,
/// «خمس الاف». The result is in hundredths (8.5 → 850) so the caller picks the currency's decimals.
abstract class SpokenNumbers {
  // every key is written the way `foldArabic` leaves a word (ة→ه, ى→ي, أ→ا, ئ→ي)
  static const _units = <String, int>{
    'واحد': 1,
    'اثنين': 2,
    'اتنين': 2,
    'ثنتين': 2,
    'ثلاثه': 3,
    'تلاته': 3,
    'ثلاث': 3,
    'تلات': 3,
    'اربعه': 4,
    'اربع': 4,
    'خمسه': 5,
    'خمس': 5,
    'سته': 6,
    'ست': 6,
    'سبعه': 7,
    'سبع': 7,
    'ثمانيه': 8,
    'تمانيه': 8,
    'ثماني': 8,
    'تمان': 8,
    'تسعه': 9,
    'تسع': 9,
    'عشره': 10,
    'عشر': 10,
    'احدعشر': 11,
    'حداشر': 11,
    'اثنعشر': 12,
    'اتناشر': 12,
    'ثلاثطعشر': 13,
    'تلطاشر': 13,
    'تلاتاشر': 13,
    'اربعطعشر': 14,
    'اربعتاشر': 14,
    'خمسطعشر': 15,
    'خمستاشر': 15,
    'سطعشر': 16,
    'ستاشر': 16,
    'سبعطعشر': 17,
    'سبعتاشر': 17,
    'ثمانطعشر': 18,
    'تمنتاشر': 18,
    'تسعطعشر': 19,
    'تسعتاشر': 19,
    'عشرين': 20,
    'ثلاثين': 30,
    'تلاتين': 30,
    'اربعين': 40,
    'خمسين': 50,
    'ستين': 60,
    'سبعين': 70,
    'ثمانين': 80,
    'تمانين': 80,
    'تسعين': 90,
    'ميه': 100,
    'مايه': 100,
    'ميتين': 200,
    'مئتين': 200,
    'ثلاثميه': 300,
    'تلاتميه': 300,
    'تلتميه': 300,
    'ثلثميه': 300,
    'اربعميه': 400,
    'ربعميه': 400,
    'خمسميه': 500,
    'خمسمايه': 500,
    'ستميه': 600,
    'سبعميه': 700,
    'ثمانميه': 800,
    'تمنميه': 800,
    'تسعميه': 900,
  };

  /// A thousand, and two thousand; «الاف» multiplies the number before it.
  static const _thousands = <String, int>{'الف': 1000, 'الفين': 2000};
  static const _multiplier = 'الاف';

  /// Is [word] a number: digits, or one of the words above?
  static bool isNumber(String word) {
    final w = _bare(word);
    return _digits.hasMatch(w) ||
        _units.containsKey(w) ||
        _thousands.containsKey(w) ||
        w == _multiplier;
  }

  static final _digits = RegExp(r'^\d+([.,]\d{1,2})?$');

  /// The word without a glued «و» (and, as in «وخمسين») or «ب» (for, as in «بثلاثميه»), when what is left is a number.
  static String _bare(String word) {
    final w = foldArabic(word);
    if (w.length > 1 && (w.startsWith('و') || w.startsWith('ب'))) {
      final rest = w.substring(1);
      if (_digits.hasMatch(rest) ||
          _units.containsKey(rest) ||
          _thousands.containsKey(rest) ||
          rest == _multiplier) {
        return rest;
      }
    }
    return w;
  }

  /// Joins a run of words into hundredths, or `null` when [words] is not one number. «ثلاث الاف وخمسميه» = 3500.
  static int? parse(List<String> words) {
    if (words.isEmpty) return null;
    var total = 0;
    var pending = 0;
    for (final raw in words) {
      final w = _bare(raw);
      if (_digits.hasMatch(w)) {
        // digits alone: «8.5» keeps its fraction, whole numbers are taken as they are
        if (words.length == 1) {
          final d = double.parse(w.replaceAll(',', '.'));
          return (d * 100).round();
        }
        pending += int.parse(w.split(RegExp('[.,]')).first) * 100;
      } else if (_units.containsKey(w)) {
        pending += _units[w]! * 100;
      } else if (w == 'الفين') {
        total += 2000 * 100;
      } else if (w == 'الف') {
        // «الف» alone is a thousand; after a number («ثلاثه الف») it multiplies it
        total += (pending == 0 ? 1 : pending ~/ 100) * 1000 * 100;
        pending = 0;
      } else if (w == _multiplier) {
        total += (pending == 0 ? 1 : pending ~/ 100) * 1000 * 100;
        pending = 0;
      } else {
        return null;
      }
    }
    final sum = total + pending;
    return sum > 0 ? sum : null;
  }
}
