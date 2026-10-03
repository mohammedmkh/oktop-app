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
