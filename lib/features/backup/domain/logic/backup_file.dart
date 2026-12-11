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
  }) =>
      {
        'format': format,
        'version': version,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'business': business,
        'contacts': contacts,
        'transactions': transactions,
        'unsent': unsent,
      };

  /// `zadah-daftar-2026-12-11.json`
  static String fileName(DateTime day) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'zadah-daftar-${day.year}-${two(day.month)}-${two(day.day)}.json';
  }
}
