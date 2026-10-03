import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_now_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';

/// Runs the sync and tells the screens where it stands. It starts when the app opens (and again when the connection
/// comes back); a manual [sync] and, later, a sync after each recorded entry use the same call.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit({
    required this.syncNowUseCase,
    required this.syncInfoUseCase,
    required this.connectivity,
  }) : super(const SyncState());

  final SyncNowUseCase syncNowUseCase;
  final SyncInfoUseCase syncInfoUseCase;
  final Connectivity connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  var _running = false;

  /// Syncs now and again every time the connection comes back. Safe to call twice.
  Future<void> start() async {
    _subscription ??= connectivity.onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) sync();
    });
    await sync();
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  Future<void> sync() async {
    // a removed phone is not allowed to sync any more; one sync at a time
    if (_running || state.phase == SyncPhase.revoked) return;
    _running = true;
    try {
      emit(state.copyWith(phase: SyncPhase.syncing));
      final result = await syncNowUseCase();
      final info = await syncInfoUseCase();
      if (isClosed) return;
      result.fold(
        (failure) => emit(SyncState(
          phase: switch (failure.code) {
            'NETWORK_ERROR' || 'TIMEOUT' => SyncPhase.offline,
            'DEVICE_REVOKED' => SyncPhase.revoked,
            _ => SyncPhase.failed,
          },
          pending: info.pending,
          lastSyncAt: info.lastSyncAt,
          failureCode: failure.code,
        )),
        (_) => emit(SyncState(
          pending: info.pending,
          lastSyncAt: info.lastSyncAt,
        )),
      );
    } finally {
      _running = false;
    }
  }

  @override
  Future<void> close() {
    stop();
    return super.close();
  }
}
