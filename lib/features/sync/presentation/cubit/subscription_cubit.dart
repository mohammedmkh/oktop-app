import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/usecases/schedule_subscription_notices_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_access_usecase.dart';

/// The subscription's end as the home screen shows it; the state is the access itself.
class SubscriptionCubit extends Cubit<SubscriptionAccess> {
  SubscriptionCubit({
    required WatchAccessUseCase watchAccessUseCase,
    required this.scheduleNoticesUseCase,
  }) : super(const SubscriptionAccess()) {
    _sub = watchAccessUseCase().listen(emit);
  }

  final ScheduleSubscriptionNoticesUseCase scheduleNoticesUseCase;
  late final StreamSubscription<SubscriptionAccess> _sub;
  DateTime? _scheduledFor;
  bool _scheduled = false;

  /// The phone's own notifications, once per end date (a renewal moves them, or removes them).
  Future<void> schedule({
    required String title,
    required String soonBody,
    required String todayBody,
  }) async {
    final endsAt = state.endsAt;
    if (_scheduled && endsAt == _scheduledFor) return;
    _scheduled = true;
    _scheduledFor = endsAt;
    await scheduleNoticesUseCase(
        endsAt: endsAt, title: title, soonBody: soonBody, todayBody: todayBody);
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
