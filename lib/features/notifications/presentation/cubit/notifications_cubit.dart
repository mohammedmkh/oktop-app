import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/usecases/notifications_usecases.dart';

/// The notices; `null` until the first read.
class NotificationsCubit extends Cubit<List<AppNotice>?> {
  NotificationsCubit({
    required WatchNoticesUseCase watchNoticesUseCase,
    required this.markNoticesReadUseCase,
    required this.clearNoticesUseCase,
  }) : super(null) {
    _sub = watchNoticesUseCase().listen(emit);
  }

  final MarkNoticesReadUseCase markNoticesReadUseCase;
  final ClearNoticesUseCase clearNoticesUseCase;
  late final StreamSubscription<List<AppNotice>> _sub;

  Future<void> markRead([String? id]) => markNoticesReadUseCase(id);

  Future<void> clear() => clearNoticesUseCase();

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
