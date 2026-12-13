import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_now_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_sync_progress_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';

/// Runs the sync and tells the screens where it stands. It starts when the app opens (and again when the connection
/// comes back); a manual [sync] and, later, a sync after each recorded entry use the same call.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit({
    required this.syncNowUseCase,
    required this.syncInfoUseCase,
    required this.connectivity,
    required this.watchSyncProgressUseCase,
    this.pacing,
  }) : super(const SyncState()) {
    _pending = syncInfoUseCase.watchPending().listen((n) {
      if (!isClosed && n != state.pending) emit(state.copyWith(pending: n));
    });
    _progress = watchSyncProgressUseCase().listen((p) {
      if (isClosed) return;
      if (p == null) {
        emit(state.copyWith(catchUp: () => null, catchUpSkipped: false));
      } else {
        emit(state.copyWith(
          catchUp: () => p,
          catchUpStartedAt:
              state.catchUp == null ? DateTime.now() : state.catchUpStartedAt,
        ));
      }
    });
  }

  final SyncNowUseCase syncNowUseCase;
  final SyncInfoUseCase syncInfoUseCase;
  final Connectivity connectivity;
  final WatchSyncProgressUseCase watchSyncProgressUseCase;
  StreamSubscription<dynamic>? _progress;
  StreamSubscription<int>? _pending;

  /// How long to wait before trying a big download again after it broke off.
  static const catchUpRetryWait = Duration(seconds: 10);

  /// How long to wait after a save before syncing: the operator's delay plus a random extra. `null` = no wait.
  final Future<Duration> Function()? pacing;
  Timer? _soon;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _backoff;
  var _running = false;

  /// A phone removed from the account, a suspended business, or an app that is too old must not sync any more.
  bool get _blocked => const {
        SyncPhase.revoked,
        SyncPhase.suspended,
        SyncPhase.upgradeRequired
      }.contains(state.phase);

  /// How long to wait after the server says "too many requests".
  static const rateLimitedWait = Duration(seconds: 60);

  /// Syncs now and again every time the connection comes back. Safe to call twice.
  Future<void> start() async {
    // opened again (after signing in anew, say): a block from before no longer holds
    if (_blocked) emit(const SyncState());
    _subscription ??= connectivity.onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) {
        sync();
      } else if (!_blocked) {
        // said at once: nothing else would tell until the next save is sent
        emit(state.copyWith(phase: SyncPhase.offline));
      }
    });
    await sync();
  }

  /// After the vendor saved something: sync once the calm wait is over, so a run of entries becomes one request. A save
  /// during the wait joins the same sync. The manual button ([sync]) and opening the app stay immediate.
  Future<void> syncSoon() async {
    if (_blocked || _soon != null) return;
    final wait = await pacing?.call() ?? Duration.zero;
    if (_soon != null || isClosed) return;
    _soon = Timer(wait, () {
      _soon = null;
      sync();
    });
  }

  /// «متابعة بدون تحديث»: open the app with what has come so far. Not for a phone with nothing on it.
  void skipCatchUp() {
    final c = state.catchUp;
    if (c == null || c.firstRun) return;
    emit(state.copyWith(catchUpSkipped: true));
  }

  /// «أكمل التحديث»: show the download screen again.
  void resumeCatchUp() => emit(state.copyWith(catchUpSkipped: false));

  void stop() {
    _soon?.cancel();
    _soon = null;
    _subscription?.cancel();
    _subscription = null;
    _backoff?.cancel();
    _backoff = null;
  }

  Future<void> sync() async {
    // one sync at a time, and none for a phone that is blocked
    if (_running || _blocked) return;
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
            'SERVER_UNREACHABLE' => SyncPhase.serverDown,
            'DEVICE_REVOKED' => SyncPhase.revoked,
            'TENANT_SUSPENDED' => SyncPhase.suspended,
            'CLIENT_UPGRADE_REQUIRED' => SyncPhase.upgradeRequired,
            _ => SyncPhase.failed,
          },
          pending: info.pending,
          rejected: info.rejected,
          lastSyncAt: info.lastSyncAt,
          failureCode: failure.code,
          // a download that broke off stays on screen, and goes on from where it stopped
          catchUp: state.catchUp,
          catchUpStartedAt: state.catchUpStartedAt,
          catchUpSkipped: state.catchUpSkipped,
        )),
        (_) => emit(SyncState(
          pending: info.pending,
          rejected: info.rejected,
          lastSyncAt: info.lastSyncAt,
        )),
      );
      if (state.catchUp != null &&
          const {SyncPhase.serverDown, SyncPhase.failed, SyncPhase.offline}
              .contains(state.phase)) {
        // try again by itself; the connection coming back also starts a sync
        _backoff?.cancel();
        _backoff = Timer(catchUpRetryWait, sync);
      }
      if (state.failureCode == 'RATE_LIMITED') {
        // back off, then try again once
        _backoff?.cancel();
        _backoff = Timer(rateLimitedWait, sync);
      }
    } finally {
      _running = false;
    }
  }

  @override
  Future<void> close() {
    stop();
    _progress?.cancel();
    _pending?.cancel();
    return super.close();
  }
}
