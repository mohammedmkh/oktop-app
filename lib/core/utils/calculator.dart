import 'package:oktop_app/core/utils/money.dart';

/// The calculator of the amount keypad: `12 + 8.5 + 25`, `3 × 4.5`, `100 ÷ 3`. Pure integer arithmetic in minor units:
/// a sum's operands are money, the right side of `×` and `÷` is a plain number, and a division rounds half up.
abstract class Calculator {
  static const ops = ['+', '−', '×', '÷'];

  /// The total in minor units, or `null` when the expression is not complete or not valid (empty, ends with an
  /// operator, a division by zero, a negative total).
  static int? evaluate(String expression, {required int exponent}) {
    final tokens = tokenize(expression);
    if (tokens.isEmpty || ops.contains(tokens.last)) return null;
    var total = 0;
    var sign = 1;
    int? term;
    String? pending; // × or ÷ waiting for its number
    for (final tok in tokens) {
      if (tok == '+' || tok == '−') {
        if (term == null) return null;
        total += sign * term;
        term = null;
        sign = tok == '+' ? 1 : -1;
      } else if (tok == '×' || tok == '÷') {
        if (term == null) return null;
        pending = tok;
      } else if (pending != null) {
        final n = _fraction(tok);
        if (n == null || term == null) return null;
        if (pending == '×') {
          term = _round(term * n.$1, n.$2);
        } else {
          if (n.$1 == 0) return null;
          term = _round(term * n.$2, n.$1);
        }
        pending = null;
      } else {
        term = Money.parse(tok, exponent: exponent);
        if (term == null) return null;
      }
    }
    if (term == null) return null;
    total += sign * term;
    return total < 0 ? null : total;
  }

  /// `12+8.5` → `['12', '+', '8.5']`.
  static List<String> tokenize(String expression) {
    final out = <String>[];
    var number = '';
    for (final ch in expression.split('')) {
      if (ops.contains(ch)) {
        if (number.isNotEmpty) out.add(number);
        number = '';
        out.add(ch);
      } else if (ch != ' ') {
        number += ch;
      }
    }
    if (number.isNotEmpty) out.add(number);
    return out;
  }

  /// True when [expression] has an operator, so the screen shows the total under it.
  static bool hasOperator(String expression) =>
      tokenize(expression).any(ops.contains);

  /// `4.5` → (45, 10).
  static (int, int)? _fraction(String s) {
    final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(s);
    if (m == null) return null;
    final dec = m.group(2) ?? '';
    var den = 1;
    for (var i = 0; i < dec.length; i++) {
      den *= 10;
    }
    return (int.parse('${m.group(1)}$dec'), den);
  }

  static int _round(int num, int den) => (2 * num + den) ~/ (2 * den);
}
