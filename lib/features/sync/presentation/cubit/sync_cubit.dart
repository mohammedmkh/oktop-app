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
    this.pacing,
  }) : super(const SyncState());

  final SyncNowUseCase syncNowUseCase;
  final SyncInfoUseCase syncInfoUseCase;
  final Connectivity connectivity;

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
      if (!results.contains(ConnectivityResult.none)) sync();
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
            'DEVICE_REVOKED' => SyncPhase.revoked,
            'TENANT_SUSPENDED' => SyncPhase.suspended,
            'CLIENT_UPGRADE_REQUIRED' => SyncPhase.upgradeRequired,
            _ => SyncPhase.failed,
          },
          pending: info.pending,
          rejected: info.rejected,
          lastSyncAt: info.lastSyncAt,
          failureCode: failure.code,
        )),
        (_) => emit(SyncState(
          pending: info.pending,
          rejected: info.rejected,
          lastSyncAt: info.lastSyncAt,
        )),
      );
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
    return super.close();
  }
}
