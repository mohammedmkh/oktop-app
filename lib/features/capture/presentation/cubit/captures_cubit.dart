import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';

/// The list of photographed pages, kept current from the phone's own database, and the actions on a page.
class CapturesState {
  const CapturesState({this.pages, this.busy = const {}, this.failureCode});

  /// `null` until the first read.
  final List<CapturePage>? pages;

  /// Pages with an action in progress.
  final Set<String> busy;

  /// The last action's failure, shown once.
  final String? failureCode;

  bool get hasPageInProgress => pages?.any((p) => p.status.inProgress) ?? false;

  CapturesState copyWith({
    List<CapturePage>? pages,
    Set<String>? busy,
    String? failureCode,
    bool clearFailure = false,
  }) =>
      CapturesState(
        pages: pages ?? this.pages,
        busy: busy ?? this.busy,
        failureCode: clearFailure ? null : (failureCode ?? this.failureCode),
      );
}

class CapturesCubit extends Cubit<CapturesState> {
  final WatchPagesUseCase watchPagesUseCase;
  final RetryPageUseCase retryPageUseCase;
  final UndoPageUseCase undoPageUseCase;

  CapturesCubit({
    required this.watchPagesUseCase,
    required this.retryPageUseCase,
    required this.undoPageUseCase,
  }) : super(const CapturesState()) {
    _subscription = watchPagesUseCase()
        .listen((pages) => emit(state.copyWith(pages: pages)));
  }

  late final StreamSubscription<List<CapturePage>> _subscription;

  /// Reads a failed page again.
  Future<void> retry(String id) => _act(id, () => retryPageUseCase(id));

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
    _subscription.cancel();
    return super.close();
  }
}
