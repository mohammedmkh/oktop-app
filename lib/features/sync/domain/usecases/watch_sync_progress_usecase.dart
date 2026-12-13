import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class WatchSyncProgressUseCase {
  WatchSyncProgressUseCase({required this.repository});

  final SyncRepository repository;

  Stream<SyncProgress?> call() => repository.watchProgress();
}
