/// The period chips; `custom` = the person picked a date.
enum StatementPreset { month, quarter, all, custom }

enum StatementStep { choosing, preparing, ready }

class StatementState {
  const StatementState({
    this.step = StatementStep.choosing,
    this.preset = StatementPreset.month,
    this.from,
    this.to = '',
    this.firstDayOnPhone = '',
    this.done = 0,
    this.total = 0,
    this.path,
    this.failureCode,
  });

  final StatementStep step;
  final StatementPreset preset;

  /// `YYYY-MM-DD`; `null` = the whole statement.
  final String? from;
  final String to;

  /// The oldest day the phone keeps; empty until read.
  final String firstDayOnPhone;

  /// Older entries read from the server so far, out of how many.
  final int done;
  final int total;

  /// The written PDF.
  final String? path;
  final String? failureCode;

  bool get needsInternet =>
      from == null || from!.compareTo(firstDayOnPhone) < 0;

  StatementState copyWith({
    StatementStep? step,
    StatementPreset? preset,
    String? from,
    bool clearFrom = false,
    String? to,
    String? firstDayOnPhone,
    int? done,
    int? total,
    String? path,
    String? failureCode,
    bool clearFailure = false,
  }) =>
      StatementState(
        step: step ?? this.step,
        preset: preset ?? this.preset,
        from: clearFrom ? null : (from ?? this.from),
        to: to ?? this.to,
        firstDayOnPhone: firstDayOnPhone ?? this.firstDayOnPhone,
        done: done ?? this.done,
        total: total ?? this.total,
        path: path ?? this.path,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
      );
}
