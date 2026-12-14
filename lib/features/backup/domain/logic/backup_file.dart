/// The backup file (Z210): what the phone holds, written as one JSON document the merchant keeps where they like
/// (WhatsApp, Drive). Restoring it later only adds what the server is missing: every row keeps its phone-made id, and
/// the server answers `duplicate` to an id it already has, so nothing is ever erased or doubled.
class BackupFile {
  static const format = 'zadah-daftar-backup';
  static const version = 1;

  /// The document: the people, the entries on the phone and every fact not sent yet (the part a lost phone would lose).
  static Map<String, dynamic> build({
    required DateTime exportedAt,
    required Object? business,
    required List<Map<String, dynamic>> contacts,
    required List<Map<String, dynamic>> transactions,
    required List<Map<String, dynamic>> unsent,
    bool complete = true,
  }) =>
      {
        'format': format,
        'version': version,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        // false = only the phone's days, made without the server
        'complete': complete,
        'business': business,
        'contacts': contacts,
        'transactions': transactions,
        'unsent': unsent,
      };

  /// Every entry once: the server's record, and what only the phone has (not sent yet).
  static List<Map<String, dynamic>> merge(
      List<Map<String, dynamic>> server, List<Map<String, dynamic>> phone) {
    final ids = {for (final r in server) r['id']};
    return [
      ...server,
      for (final r in phone)
        if (!ids.contains(r['id'])) r,
    ];
  }

  /// `zadah-daftar-2026-12-11.json`
  static String fileName(DateTime day, {String extension = 'json'}) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'zadah-daftar-${day.year}-${two(day.month)}-${two(day.day)}.$extension';
  }
}
