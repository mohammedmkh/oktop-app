import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/reminders/domain/entities/reminder.dart';
import 'package:oktop_app/features/reminders/domain/logic/reminder_days.dart';
import 'package:oktop_app/features/reminders/domain/repositories/reminders_repository.dart';

class RemindersState {
  const RemindersState({this.reminders});

  /// `null` until the first read.
  final List<Reminder>? reminders;

  List<Reminder> of(ReminderWhen w, DateTime now) => [
        for (final r in reminders ?? const <Reminder>[])
          if (whenIs(r.day, now) == w) r
      ];
}

/// The collection reminders: soon, today and old (days that passed), each customer once.
class RemindersCubit extends Cubit<RemindersState> {
  RemindersCubit({required this.repository, DateTime Function()? clock})
      : clock = clock ?? DateTime.now,
        super(const RemindersState()) {
    _subscription =
        repository.watch().listen((r) => emit(RemindersState(reminders: r)));
  }

  final RemindersRepository repository;
  final DateTime Function() clock;
  StreamSubscription<List<Reminder>>? _subscription;

  Future<void> clear(String contactId) => repository.clear(contactId);

  /// Moves a reminder to another day (for example one that passed).
  Future<void> moveTo(String contactId, DateTime day) =>
      repository.set(contactId, day);

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
