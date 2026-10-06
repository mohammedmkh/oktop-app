/// The first-run setup: the cash in the drawer per currency (typed as text), and the progress of confirming.
class LedgerSetupState {
  const LedgerSetupState({
    this.opening = const {},
    this.submitting = false,
    this.failureCode,
    this.done = false,
  });

  /// Currency code → what the vendor typed for the cash he starts with (empty = none).
  final Map<String, String> opening;
  final bool submitting;
  final String? failureCode;
  final bool done;

  LedgerSetupState copyWith({
    Map<String, String>? opening,
    bool? submitting,
    String? failureCode,
    bool clearFailure = false,
    bool? done,
  }) =>
      LedgerSetupState(
        opening: opening ?? this.opening,
        submitting: submitting ?? this.submitting,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        done: done ?? this.done,
      );
}
