class CaptureState {
  const CaptureState({
    required this.date,
    this.path,
    this.busy = false,
    this.failureCode,
    this.sent,
  });

  /// The day the page belongs to.
  final DateTime date;

  /// The photo, ready to send.
  final String? path;
  final bool busy;
  final String? failureCode;

  /// Set once the page is kept: `true` = the server has it, `false` = it waits for internet.
  final bool? sent;

  CaptureState copyWith(
          {DateTime? date,
          String? path,
          bool? busy,
          String? failureCode,
          bool? sent}) =>
      CaptureState(
        date: date ?? this.date,
        path: path ?? this.path,
        busy: busy ?? this.busy,
        failureCode: failureCode,
        sent: sent,
      );
}
