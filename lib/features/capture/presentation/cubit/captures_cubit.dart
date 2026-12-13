import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';

/// The list of photographed pages, kept current from the phone's own database, and the actions on a page.
class CapturesState {
  const CapturesState(
      {this.pages, this.busy = const {}, this.failureCode, this.daily});

  /// `null` until the first read.
  final List<CapturePage>? pages;

  /// Pages with an action in progress.
  final Set<String> busy;

  /// The last action's failure, shown once.
  final String? failureCode;

  /// How many pages are left today; `null` = no daily limit.
  final ({int left, int limit})? daily;

  bool get hasPageInProgress => pages?.any((p) => p.status.inProgress) ?? false;

  CapturesState copyWith({
    List<CapturePage>? pages,
    Set<String>? busy,
    String? failureCode,
    bool clearFailure = false,
    ({int left, int limit})? daily,
  }) =>
      CapturesState(
        pages: pages ?? this.pages,
        busy: busy ?? this.busy,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
        daily: daily ?? this.daily,
      );
}

class CapturesCubit extends Cubit<CapturesState> {
  final WatchPagesUseCase watchPagesUseCase;
  final WatchDailyPagesUseCase watchDailyPagesUseCase;
  final SendWaitingPagesUseCase sendWaitingPagesUseCase;
  final RetryPageUseCase retryPageUseCase;
  final DiscardPageUseCase discardPageUseCase;
  final UndoPageUseCase undoPageUseCase;

  CapturesCubit({
    required this.watchPagesUseCase,
    required this.watchDailyPagesUseCase,
    required this.sendWaitingPagesUseCase,
    required this.retryPageUseCase,
    required this.discardPageUseCase,
    required this.undoPageUseCase,
  }) : super(const CapturesState()) {
    _pages = watchPagesUseCase()
        .listen((pages) => emit(state.copyWith(pages: pages)));
    _daily = watchDailyPagesUseCase()
        .listen((daily) => emit(state.copyWith(daily: daily)));
  }

  late final StreamSubscription<List<CapturePage>> _pages;
  late final StreamSubscription<({int left, int limit})?> _daily;

  Future<void> sendWaiting() => sendWaitingPagesUseCase();

  /// Reads a failed page again.
  Future<void> retry(String id) => _act(id, () => retryPageUseCase(id));

  /// Drops a page that was not saved.
  Future<void> discard(String id) => _act(id, () => discardPageUseCase(id));

  /// Undoes a saved page.
  Future<void> undo(String id) => _act(id, () => undoPageUseCase(id));

  Future<void> _act(String id, Future<dynamic> Function() action) async {
    if (state.busy.contains(id)) return;
    emit(state.copyWith(busy: {...state.busy, id}, clearFailure: true));
    final result = await action();
    emit(state.copyWith(
      busy: {...state.busy}..remove(id),
      failureCode:
          result.isLeft() ? result.fold((f) => f.pageCode, (_) => null) : null,
    ));
  }

  @override
  Future<void> close() {
    _pages.cancel();
    _daily.cancel();
    return super.close();
  }
}
