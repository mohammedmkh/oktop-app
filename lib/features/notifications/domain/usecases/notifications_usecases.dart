import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/repositories/notifications_repository.dart';

class WatchNoticesUseCase {
  WatchNoticesUseCase({required this.repository});

  final NotificationsRepository repository;

  Stream<List<AppNotice>> call() => repository.watch();
}

class MarkNoticesReadUseCase {
  MarkNoticesReadUseCase({required this.repository});

  final NotificationsRepository repository;

  Future<void> call([String? id]) => repository.markRead(id);
}

class ClearNoticesUseCase {
  ClearNoticesUseCase({required this.repository});

  final NotificationsRepository repository;

  Future<void> call() => repository.clear();
}
