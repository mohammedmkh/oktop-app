import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Green: everything is up to date and sent. Orange: no connection, or facts still waiting to be sent.
/// A tap syncs now.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key, this.compact = false});

  /// Only the state's icon in a small circle (for a light header), no words.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, state) {
        final (color, icon, label) = switch (state.phase) {
          SyncPhase.syncing => (
              Theme.of(context).colorScheme.primary,
              Icons.sync,
              t.syncSyncing
            ),
          // what is waiting matters more than why
          SyncPhase.offline when state.pending > 0 => (
              AppColors.unconfirmed,
              Icons.cloud_off,
              t.syncPending(state.pending)
            ),
          SyncPhase.offline => (
              AppColors.unconfirmed,
              Icons.cloud_off,
              t.syncOffline
            ),
          SyncPhase.serverDown => (
              AppColors.unconfirmed,
              Icons.cloud_sync_outlined,
              t.syncServerDown
            ),
          SyncPhase.failed => (
              AppColors.unconfirmed,
              Icons.sync_problem,
              t.syncFailed
            ),
          SyncPhase.revoked => (
              AppColors.debt,
              Icons.phonelink_erase,
              t.syncRevoked
            ),
          SyncPhase.suspended => (AppColors.debt, Icons.block, t.syncSuspended),
          SyncPhase.upgradeRequired => (
              AppColors.debt,
              Icons.system_update,
              t.syncUpgrade
            ),
          SyncPhase.idle when state.pending > 0 => (
              AppColors.unconfirmed,
              Icons.cloud_upload_outlined,
              t.syncPending(state.pending)
            ),
          SyncPhase.idle when state.lastSyncAt == null => (
              AppColors.unconfirmed,
              Icons.cloud_off,
              t.syncNever
            ),
          SyncPhase.idle => (
              AppColors.confirmed,
              Icons.cloud_done_outlined,
              t.syncUpToDate
            ),
        };
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // a failed sync says why (the code), so it can be told to whoever fixes it
            if (state.phase == SyncPhase.failed && state.failureCode != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${t.syncFailed}: ${state.failureCode}')));
            } else if (compact) {
              // the small icon has no words: say the state, and how many wait to go up
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(
                        state.pending > 0 && state.phase != SyncPhase.syncing
                            ? t.syncPending(state.pending)
                            : label)));
            }
            context.read<SyncCubit>().sync();
          },
          child: compact
              ? Container(
                  height: 34,
                  padding: EdgeInsets.symmetric(
                      horizontal: state.pending > 0 ? 10 : 8),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(17)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: color),
                      // what waits to go up, always visible
                      if (state.pending > 0) ...[
                        const SizedBox(width: 5),
                        Text('${state.pending}',
                            style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ],
                  ),
                )
              : Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    // it sits on the green app bar: a white pill keeps every state readable
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(label,
                            style: TextStyle(
                                color: color, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
