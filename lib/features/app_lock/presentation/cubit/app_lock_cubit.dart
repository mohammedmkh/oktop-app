import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/app_lock/domain/usecases/app_lock_usecases.dart';

class AppLockState {
  const AppLockState({required this.enabled, this.locked = false});

  final bool enabled;
  final bool locked;
}

/// Locks on opening and after the app was away for a while; the phone itself does the verifying.
class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit({
    required this.mustLockUseCase,
    required this.unlockUseCase,
    required this.toggleAppLockUseCase,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(AppLockState(
            enabled: mustLockUseCase.enabled,
            locked: mustLockUseCase.enabled));

  final MustLockUseCase mustLockUseCase;
  final UnlockUseCase unlockUseCase;
  final ToggleAppLockUseCase toggleAppLockUseCase;
  final DateTime Function() _clock;

  /// A look at WhatsApp or the camera and back does not ask again.
  static const grace = Duration(minutes: 1);

  DateTime? _leftAt;
  var _asking = false;

  /// On start: unlock at once if the phone can no longer verify anyone.
  Future<void> start() async {
    if (state.locked && !await mustLockUseCase()) {
      emit(AppLockState(enabled: state.enabled));
    }
  }

  void left() => _leftAt ??= _clock();

  Future<void> returned() async {
    final left = _leftAt;
    _leftAt = null;
    if (left == null || state.locked || _clock().difference(left) < grace) {
      return;
    }
    if (await mustLockUseCase()) {
      emit(AppLockState(enabled: state.enabled, locked: true));
    }
  }

  Future<void> unlock(String reason) async {
    if (_asking || !state.locked) return;
    _asking = true;
    final ok = await unlockUseCase(reason);
    _asking = false;
    if (ok && !isClosed) emit(AppLockState(enabled: state.enabled));
  }

  /// `false` when the phone has no screen lock to use.
  Future<bool> toggle(String reason) async {
    _asking = true;
    final enabled = await toggleAppLockUseCase(reason);
    _asking = false;
    if (enabled == null) return false;
    emit(AppLockState(enabled: enabled));
    return true;
  }
}
