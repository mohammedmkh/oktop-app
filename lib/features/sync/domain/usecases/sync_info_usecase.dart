import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class WatchCaptureEnabledUseCase {
  WatchCaptureEnabledUseCase({required this.repository});

  final SyncRepository repository;

  Stream<bool> call() => repository.watchCaptureEnabled();
}

/// What the sync status needs besides the result of a sync: what is waiting to be sent, and when we last synced.
class SyncInfoUseCase {
  SyncInfoUseCase({required this.repository});

  final SyncRepository repository;

  Future<({int pending, DateTime? lastSyncAt})> call() async => (
        pending: await repository.pendingCount(),
        lastSyncAt: await repository.lastSyncAt(),
      );
}
