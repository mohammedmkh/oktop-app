/// A phone number as the notebook keeps it: digits with an optional leading `+`, without spaces, dashes or brackets
/// (`+972 59-809-9091` → `+972598099091`).
String cleanPhone(String raw) {
  final trimmed = raw.trim();
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  return trimmed.startsWith('+') ? '+$digits' : digits;
}
