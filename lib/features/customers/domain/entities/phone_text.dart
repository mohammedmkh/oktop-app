/// The longest number typed: a mobile in Palestine or Saudi Arabia (`0599123456`).
const phoneLength = 10;

/// `+970…`, `00972…` or `9665…` written the local way, with a `0`.
final _countryCode =
    RegExp(r'^(?:(?:\+|00)(?:970|972|966)0?|(?:970|972|966)0?(?=5))');

/// A phone number as the notebook keeps it: digits only, without spaces, dashes or brackets, and a number of Palestine
/// or Saudi Arabia in its local form (`+972 59-809-9091` → `0598099091`). Another country's keeps its `+`.
String cleanPhone(String raw) {
  final trimmed = raw
      .replaceAll(RegExp(r'[\s\-().]'), '')
      .replaceFirst(_countryCode, '0');
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  return trimmed.startsWith('+') ? '+$digits' : digits;
}
