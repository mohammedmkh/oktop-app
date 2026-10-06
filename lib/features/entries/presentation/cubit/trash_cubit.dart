import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

class TrashState {
  const TrashState({this.entries, this.working = false, this.failedCount = 0});

  /// The cancelled entries; `null` until the first read.
  final List<EntryItem>? entries;

  /// Emptying the trash is in progress.
  final bool working;

  /// How many of the last "empty the trash" could not be erased (no internet, or changes still waiting to be sent).
  final int failedCount;

  TrashState copyWith(
          {List<EntryItem>? entries, bool? working, int? failedCount}) =>
      TrashState(
        entries: entries ?? this.entries,
        working: working ?? this.working,
        failedCount: failedCount ?? this.failedCount,
      );
}

/// The trash: the cancelled entries, and emptying it (every one erased for good).
class TrashCubit extends Cubit<TrashState> {
  TrashCubit({required this.watchVoidedUseCase, required this.deleteForeverUseCase})
      : super(const TrashState()) {
    _subscription = watchVoidedUseCase()
        .listen((entries) => emit(state.copyWith(entries: entries)));
  }

  final WatchVoidedEntriesUseCase watchVoidedUseCase;
  final DeleteEntryForeverUseCase deleteForeverUseCase;
  StreamSubscription<List<EntryItem>>? _subscription;

  /// Erases every cancelled entry; the ones that cannot be erased now stay and are counted.
  Future<void> emptyAll() async {
    final all = [...?state.entries];
    if (all.isEmpty || state.working) return;
    emit(state.copyWith(working: true, failedCount: 0));
    var failed = 0;
    for (final e in all) {
      final result = await deleteForeverUseCase(e.id);
      if (result.isLeft()) failed++;
    }
    if (isClosed) return;
    emit(state.copyWith(working: false, failedCount: failed));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
