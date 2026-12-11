import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

enum SyncPhase {
  idle,
  syncing,
  offline,
  failed,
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
  });

  final SyncPhase phase;

  /// Facts made on the phone that the server has not accepted yet.
  final int pending;

  /// Facts the server refused, with its reason; shown in «المزيد».
  final List<RejectedFact> rejected;
  final DateTime? lastSyncAt;

  /// Why the last sync failed (`phase` is `failed`).
  final String? failureCode;

  bool get isGreen =>
      phase == SyncPhase.idle && pending == 0 && lastSyncAt != null;

  SyncState copyWith({SyncPhase? phase}) => SyncState(
        phase: phase ?? this.phase,
        pending: pending,
        rejected: rejected,
        lastSyncAt: lastSyncAt,
        failureCode: failureCode,
      );
}
