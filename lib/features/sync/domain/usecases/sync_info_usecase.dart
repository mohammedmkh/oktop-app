import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class WatchCaptureEnabledUseCase {
  WatchCaptureEnabledUseCase({required this.repository});

  final SyncRepository repository;

  Stream<bool> call() => repository.watchCaptureEnabled();
}

class WatchPersonalUseCase {
  WatchPersonalUseCase({required this.repository});

  final SyncRepository repository;

  Stream<bool> call() => repository.watchPersonal();
}

class WatchVoiceEnabledUseCase {
  WatchVoiceEnabledUseCase({required this.repository});

  final SyncRepository repository;

  Stream<bool> call() => repository.watchVoiceEnabled();
}

/// What the sync status needs besides the result of a sync: what is waiting to be sent, and when we last synced.
class SyncInfoUseCase {
  SyncInfoUseCase({required this.repository});

  final SyncRepository repository;

  /// The number waiting to be sent, live: the status must change the moment something is recorded.
  Stream<int> watchPending() => repository.watchPending();

  Future<({int pending, List<RejectedFact> rejected, DateTime? lastSyncAt})>
      call() async => (
            pending: await repository.pendingCount(),
            rejected: await repository.rejectedFacts(),
            lastSyncAt: await repository.lastSyncAt(),
          );
}
