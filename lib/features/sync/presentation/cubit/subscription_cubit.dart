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
  (DateTime?, SubscriptionStage)? _scheduledFor;

  /// The phone's own notifications, once per end date and stage (a renewal moves them, or removes them).
  Future<void> schedule({
    required String title,
    required String soonBody,
    required String todayBody,
    required String stoppedBody,
    required String renewedBody,
    String? nowBody,
  }) async {
    final endsAt = state.endsAt;
    final next = (endsAt, state.stage);
    if (next == _scheduledFor) return;
    _scheduledFor = next;
    await scheduleNoticesUseCase(
        endsAt: endsAt,
        title: title,
        soonBody: soonBody,
        todayBody: todayBody,
        writeUntil: state.writeUntil,
        stoppedBody: stoppedBody,
        renewedBody: renewedBody,
        nowBody: nowBody,
        nowMark: state.stage.name);
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
