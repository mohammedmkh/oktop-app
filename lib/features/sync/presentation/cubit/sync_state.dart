import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

enum SyncPhase {
  idle,
  syncing,
  offline,
  failed,

  /// The phone has internet but the server did not answer in time.
  serverDown,
  revoked,
  suspended,
  upgradeRequired
}

/// What the vendor is told about the sync: green when everything is up to date and sent, orange otherwise.
class SyncState {
  const SyncState({
    this.phase = SyncPhase.idle,
    this.pending = 0,
    this.rejected = const [],
    this.lastSyncAt,
    this.failureCode,
    this.catchUp,
    this.catchUpStartedAt,
    this.catchUpSkipped = false,
  });

  final SyncPhase phase;

  /// Facts made on the phone that the server has not accepted yet.
  final int pending;

  /// Facts the server refused, with its reason; shown in «المزيد».
  final List<RejectedFact> rejected;
  final DateTime? lastSyncAt;

  /// Why the last sync failed (`phase` is `failed`).
  final String? failureCode;

  /// A big download that is not finished: the screen «جارٍ تحديث دفترك» shows it until it ends.
  final SyncProgress? catchUp;
  final DateTime? catchUpStartedAt;

  /// The vendor chose «متابعة بدون تحديث» (never on a phone with nothing on it): the app opens with a warning line.
  final bool catchUpSkipped;

  /// The download screen covers the app.
  bool get showsCatchUp => catchUp != null && !catchUpSkipped;

  bool get isGreen =>
      phase == SyncPhase.idle && pending == 0 && lastSyncAt != null;

  SyncState copyWith({
    SyncPhase? phase,
    int? pending,
    SyncProgress? Function()? catchUp,
    DateTime? catchUpStartedAt,
    bool? catchUpSkipped,
  }) =>
      SyncState(
        phase: phase ?? this.phase,
        pending: pending ?? this.pending,
        rejected: rejected,
        lastSyncAt: lastSyncAt,
        failureCode: failureCode,
        catchUp: catchUp != null ? catchUp() : this.catchUp,
        catchUpStartedAt: catchUpStartedAt ?? this.catchUpStartedAt,
        catchUpSkipped: catchUpSkipped ?? this.catchUpSkipped,
      );
}
