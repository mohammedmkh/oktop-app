import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class WatchAccessUseCase {
  WatchAccessUseCase({required this.repository});

  final SyncRepository repository;

  Stream<SubscriptionAccess> call() => repository.watchAccess();
}
