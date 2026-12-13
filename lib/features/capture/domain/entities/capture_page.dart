/// Where a photographed page stands. Follows the server's `captures.status`.
enum CaptureStatus {
  /// Still on the phone: it goes to the server when there is internet.
  waiting,

  /// Uploaded, waiting to be read.
  queued,

  /// Being read.
  processing,

  /// Read: the vendor can review it.
  ready,

  /// Reading failed: it can be retried.
  failed,

  /// The vendor saved its rows into the ledger.
  committed,
  discarded,

  /// Saved, then undone.
  undone;

  static CaptureStatus parse(String value) => CaptureStatus.values
      .firstWhere((s) => s.name == value, orElse: () => CaptureStatus.failed);

  /// Still being worked on by the server: worth checking again soon.
  bool get inProgress => this == queued || this == processing;
}

/// One photographed page, as the phone knows it (the status arrives by sync).
class CapturePage {
  const CapturePage({
    required this.id,
    required this.businessDate,
    required this.takenAt,
    required this.status,
    required this.errorCode,
    required this.hasResult,
  });

  final String id;

  /// The day the page belongs to, `YYYY-MM-DD`.
  final String businessDate;
  final DateTime takenAt;
  final CaptureStatus status;

  /// Why reading failed (`status` is `failed`).
  final String? errorCode;
  final bool hasResult;
}
