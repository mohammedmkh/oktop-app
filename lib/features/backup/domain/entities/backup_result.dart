/// What the copy is written as: a table to open and read, or the full file for the system.
enum BackupFormat { excel, json }

/// A written backup file.
class BackupResult {
  const BackupResult(
      {required this.path,
      required this.people,
      required this.entries,
      required this.complete,
      this.since,
      this.mime = 'application/json'});

  /// The file's media type, for sharing and saving.
  final String mime;

  /// The day of the oldest entry in a copy that does not hold everything.
  final String? since;

  final String path;
  final int people;
  final int entries;

  /// `false` = only the entries on the phone, which does not hold all of them yet.
  final bool complete;
}
