/// A written backup file.
class BackupResult {
  const BackupResult(
      {required this.path,
      required this.people,
      required this.entries,
      required this.complete});

  final String path;
  final int people;
  final int entries;

  /// `false` = only the entries on the phone (made without the server).
  final bool complete;
}
