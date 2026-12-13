import 'package:oktop_app/core/utils/dial_code.dart';

/// The longest number typed: a mobile in Palestine or Saudi Arabia (`0599123456`).
const phoneLength = 10;

/// The dialling codes the notebook knows by name; any other is kept as typed.
const knownDialCodes = ['970', '972', '966'];

/// `+970…`, `00972…` or `9665…`: the known code and the rest, without the `0` some write after it.
final _withCode = RegExp(r'^(?:\+|00)?(970|972|966)0?(?=\d{8,9}$)');

/// A phone number as the notebook keeps it (Z229): digits only, without spaces, dashes or brackets. A number of the
/// business's own country in its local form (`+970 59-809-9091` → `0598099091`); another code keeps it with a `+`
/// (`+972598099091`), so WhatsApp opens the account the customer really has.
String cleanPhone(String raw, {String? home}) {
  final h = home ?? homeDialCode;
  final trimmed = raw.replaceAll(RegExp(r'[\s\-().]'), '');
  final m = _withCode.firstMatch(trimmed);
  if (m != null) {
    final rest = trimmed.substring(m.end);
    return m.group(1) == h ? '0$rest' : '+${m.group(1)}$rest';
  }
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  return trimmed.startsWith('+') ? '+$digits' : digits;
}

/// A kept number as the two boxes of the phone field show it: the code and the number without its leading `0`.
({String code, String number}) splitPhone(String kept, {String? home}) {
  final h = home ?? homeDialCode;
  final v = cleanPhone(kept, home: h);
  if (v.startsWith('+')) {
    final digits = v.substring(1);
    for (final c in knownDialCodes) {
      if (digits.startsWith(c)) {
        return (code: c, number: digits.substring(c.length));
      }
    }
    return (code: '', number: v);
  }
  return (code: h, number: v.startsWith('0') ? v.substring(1) : v);
}

/// A Palestinian or Saudi number that is not 9 digits after its code: probably a digit missing or extra. Only a
/// warning: a landline is shorter, and another country's number is not judged.
bool oddPhoneLength(String kept, {String? home}) {
  final parts = splitPhone(kept, home: home);
  return knownDialCodes.contains(parts.code) &&
      parts.number.isNotEmpty &&
      parts.number.length != 9;
}

/// The two boxes back into the kept number: the `0` typed in front of the number goes, the code joins it.
String joinPhone(String code, String number, {String? home}) {
  final n = number.replaceAll(RegExp(r'[^0-9+]'), '');
  if (n.isEmpty) return '';
  // a whole number pasted in the number box keeps its own code
  if (n.startsWith('+') || n.startsWith('00') || n.length > phoneLength) {
    return cleanPhone(n, home: home);
  }
  final local = n.replaceFirst(RegExp(r'^0+'), '');
  final c = code.replaceAll(RegExp(r'[^0-9]'), '');
  return cleanPhone(c.isEmpty ? '0$local' : '+$c$local', home: home);
}
