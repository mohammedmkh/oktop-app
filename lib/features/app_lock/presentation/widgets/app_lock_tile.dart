import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «قفل التطبيق»: on or off. [builder] draws the row in the look of the screen it sits in.
class AppLockTile extends StatelessWidget {
  const AppLockTile({super.key, required this.builder});

  final Widget Function(BuildContext context, bool enabled, VoidCallback onTap)
      builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<AppLockCubit, AppLockState>(
      builder: (context, state) =>
          builder(context, state.enabled, () async {
        final messenger = ScaffoldMessenger.of(context);
        if (!await context.read<AppLockCubit>().toggle(t.appLockReason)) {
          messenger.showSnackBar(SnackBar(content: Text(t.appLockNoPhoneLock)));
        }
      }),
    );
  }
}
