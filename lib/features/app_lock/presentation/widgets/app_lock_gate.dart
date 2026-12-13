import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Covers the whole app, dialogs included, while it is locked.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AppLockCubit>();
    _lifecycle =
        AppLifecycleListener(onHide: cubit.left, onShow: cubit.returned);
    cubit.start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppLockCubit, AppLockState>(
      builder: (context, state) => Stack(
        children: [
          // kept alive under the cover, so what was being typed is still there
          ExcludeFocus(excluding: state.locked, child: widget.child),
          if (state.locked) const Positioned.fill(child: _LockScreen()),
        ],
      ),
    );
  }
}

class _LockScreen extends StatefulWidget {
  const _LockScreen();

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  @override
  void initState() {
    super.initState();
    // the phone's prompt comes up by itself; the button is for after cancelling it
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  void _ask() {
    if (!mounted) return;
    context
        .read<AppLockCubit>()
        .unlock(AppLocalizations.of(context)!.appLockReason);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Material(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fingerprint, size: 72, color: AppColors.brand),
            const SizedBox(height: 16),
            Text(t.appLockLocked,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            FilledButton(onPressed: _ask, child: Text(t.appLockOpen)),
          ],
        ),
      ),
    );
  }
}
