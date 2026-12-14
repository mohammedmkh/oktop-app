import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';

abstract class NotificationsRepository {
  /// The notices, newest first, gathered and kept current while listened to.
  Stream<List<AppNotice>> watch();

  /// Marks one as read, or all of them when [id] is null.
  Future<void> markRead([String? id]);

  /// Empties the screen.
  Future<void> clear();
}
