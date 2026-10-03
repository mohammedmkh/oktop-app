/// The two kinds of notebook a vendor can keep.
enum LedgerType {
  payments,
  debts;

  /// The value the API uses.
  String get value => name;
}

/// Is the vendor's notebook ready to record in?
enum LedgerGate {
  /// Nothing downloaded yet (first sync not done): decide nothing.
  unknown,

  /// The ledger exists but its type and columns are not chosen yet: show the setup.
  needsSetup,
  ready,
}

/// What the vendor chose on the setup screen, ready to send.
class SetupDraft {
  const SetupDraft({
    required this.type,
    required this.showTime,
    required this.renamed,
    required this.hidden,
    required this.extra,
  });

  final LedgerType type;
  final bool showTime;

  /// Default columns the vendor renamed: column key → new Arabic label.
  final Map<String, String> renamed;

  /// Keys of the default columns the vendor hid.
  final Set<String> hidden;

  /// Labels of the extra text columns, in order.
  final List<String> extra;
}
