enum NoticeKind {
  collect,
  subSoon,
  subToday,
  subGrace,
  subStopped,
  subRenewed,
  rejected,
}

/// One line of the notifications screen. It keeps facts, not words: the screen writes them in the app's language.
class AppNotice {
  const AppNotice({
    required this.id,
    required this.kind,
    required this.at,
    this.data = const {},
    this.read = false,
    this.cleared = false,
  });

  /// The same happening has the same id: it is listed once.
  final String id;
  final NoticeKind kind;
  final DateTime at;
  final Map<String, String> data;
  final bool read;

  /// Cleared from the screen. It stays stored, or what it is about would raise it again.
  final bool cleared;

  bool get isSubscription =>
      kind != NoticeKind.collect && kind != NoticeKind.rejected;

  AppNotice asRead() => AppNotice(
      id: id, kind: kind, at: at, data: data, read: true, cleared: cleared);

  AppNotice asCleared() => AppNotice(
      id: id, kind: kind, at: at, data: data, read: true, cleared: true);

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'at': at.toIso8601String(),
        'data': data,
        'read': read,
        'cleared': cleared,
      };

  factory AppNotice.fromJson(Map<String, dynamic> json) => AppNotice(
        id: json['id'] as String,
        kind: NoticeKind.values.byName(json['kind'] as String),
        at: DateTime.parse(json['at'] as String),
        data: (json['data'] as Map).cast<String, String>(),
        read: json['read'] == true,
        cleared: json['cleared'] == true,
      );
}
