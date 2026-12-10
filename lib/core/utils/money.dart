/// Money is an integer in the currency's smallest unit (150.50 ILS = 15050, 12.500 JOD = 12500), always with its
/// currency. Never a `double`: floating point cannot hold an exact amount of money.
///
/// [exponent] is how many decimals the currency has (ILS and USD 2, JOD 3); the server sends it with each currency
/// (`currencies[].exponent`).
abstract class Money {
  /// The text of [minor] for a person: `150.50`, with the thousands separated (`1,250.00`). Negative is `-40.00`.
  /// [arabicDigits] writes ٠١٢٣ instead of 0123.
  static String format(int minor,
      {required int exponent, bool arabicDigits = false}) {
    final negative = minor < 0;
    final digits = minor.abs().toString().padLeft(exponent + 1, '0');
    final whole = digits.substring(0, digits.length - exponent);
    final fraction = digits.substring(digits.length - exponent);
    final grouped = _group(whole);
    final text =
        '${negative ? '-' : ''}$grouped${exponent > 0 ? '.$fraction' : ''}';
    return arabicDigits ? toArabicDigits(text) : text;
  }

  /// The sign people write for [currency]: ₪, \$, د.أ; the code itself for any other.
  static String symbol(String currency) => switch (currency) {
        'ILS' => '₪',
        'USD' => '\$',
        'JOD' => 'د.أ',
        'EUR' => '€',
        'EGP' => 'ج.م',
        'SAR' => 'ر.س',
        _ => currency,
      };

  /// [minor] with its currency's sign, as the screens show money: `1,245.00 ₪`. [whole] drops the decimals of a round
  /// amount (`1,245 ₪`), for big summary figures.
  static String show(int minor,
      {required int exponent, required String currency, bool whole = false}) {
    var text = format(minor, exponent: exponent);
    if (whole && exponent > 0 && minor % _pow10(exponent) == 0) {
      text = text.substring(0, text.length - exponent - 1);
    }
    return '$text ${symbol(currency)}';
  }

  static int _pow10(int e) {
    var v = 1;
    for (var i = 0; i < e; i++) {
      v *= 10;
    }
    return v;
  }

  /// The amount a person typed (`150`, `150.5`, `150,50`, `١٥٠٫٥٠`, `1,250.00`) as the smallest unit, or `null` when
  /// it is not an amount (empty, a letter, more decimals than the currency has, a sum too large).
  static int? parse(String input, {required int exponent}) {
    var s = toWesternDigits(input.trim());
    if (s.isEmpty) return null;
    s = s.replaceAll(RegExp(r'[\s ]'), '');
    final negative = s.startsWith('-');
    if (negative) s = s.substring(1);
    if (s.isEmpty) return null;

    // The last '.' or ',' is the decimal mark when what follows is no more than the currency's decimals;
    // anything else is a thousands separator.
    final lastMark = s.lastIndexOf(RegExp(r'[.,٫]'));
    String whole = s;
    String fraction = '';
    if (lastMark >= 0) {
      final after = s.substring(lastMark + 1);
      if (after.length <= exponent) {
        whole = s.substring(0, lastMark);
        fraction = after;
      }
    }
    // what is left of the decimal mark is plain digits, or digits grouped by thousands (1,250 or 1.250.000)
    final grouped = RegExp(r'^\d{1,3}([.,٫٬،]\d{3})+$');
    if (!RegExp(r'^\d*$').hasMatch(whole) && !grouped.hasMatch(whole)) {
      return null;
    }
    whole = whole.replaceAll(RegExp(r'[.,٫٬،]'), '');
    if (whole.isEmpty && fraction.isEmpty) return null;
    if (!RegExp(r'^\d*$').hasMatch(fraction)) return null;
    if (fraction.length > exponent) return null;

    final padded = fraction.padRight(exponent, '0');
    final minor = int.tryParse('${whole.isEmpty ? '0' : whole}$padded');
    if (minor == null || minor > _maxSafe) return null;
    return negative ? -minor : minor;
  }

  /// The largest whole number that stays exact everywhere (JavaScript numbers on the server, 2^53 - 1).
  static const int _maxSafe = 9007199254740991;

  static String _group(String whole) {
    final buffer = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
      buffer.write(whole[i]);
    }
    return buffer.toString();
  }

  static const _arabic = '٠١٢٣٤٥٦٧٨٩';

  static String toArabicDigits(String s) => s
      .replaceAllMapped(
        RegExp(r'\d'),
        (m) => _arabic[int.parse(m[0]!)],
      )
      .replaceAll('.', '٫')
      .replaceAll(',', '٬');

  static String toWesternDigits(String s) {
    final buffer = StringBuffer();
    for (final rune in s.runes) {
      final ch = String.fromCharCode(rune);
      final i = _arabic.indexOf(ch);
      buffer.write(i >= 0 ? '$i' : ch);
    }
    return buffer.toString();
  }
}
