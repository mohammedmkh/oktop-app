/// The dialling code of the business's country: a number kept the local way (`0599…`) belongs to it (Z229). Set
/// whenever the business is read or saved on the phone (`SyncStateStore`); Palestine until then.
String homeDialCode = '970';

/// `PS` → `970`, `SA` → `966`.
String dialCodeOf(Object? country) =>
    (country?.toString().toUpperCase() ?? '') == 'SA' ? '966' : '970';

/// The number for WhatsApp and the like: digits with the country code and no `+` (`0599…` → `970599…`).
String internationalPhone(String kept, {String? home}) {
  final d = kept.replaceAll(RegExp(r'[^0-9+]'), '');
  if (d.startsWith('+')) return d.substring(1);
  if (d.startsWith('00')) return d.substring(2);
  if (d.startsWith('0')) return '${home ?? homeDialCode}${d.substring(1)}';
  return d;
}
