import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// One page, where it stands, and what the vendor can do with it.
class PageCard extends StatelessWidget {
  const PageCard({super.key, required this.page, required this.busy});

  final CapturePage page;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final color = switch (page.status) {
      CaptureStatus.committed || CaptureStatus.ready => AppColors.confirmed,
      CaptureStatus.failed => AppColors.debt,
      CaptureStatus.waiting => AppColors.voided,
      _ => AppColors.unconfirmed,
    };
    final hint = switch (page.status) {
      CaptureStatus.queued || CaptureStatus.processing => t.pageBusyHint,
      // a waiting page the server refused says why
      CaptureStatus.waiting when page.errorCode != null =>
        t.pageFailure(page.errorCode!),
      CaptureStatus.failed when page.errorCode == 'NOT_A_NOTEBOOK' =>
        t.pageNotNotebookBody,
      _ => null,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.pageOf(page.businessDate),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(t.pageStatus(page),
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            if (hint != null)
              Text(hint, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            if (busy)
              const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2))
            else
              Wrap(spacing: 8, children: _actions(context, t)),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, AppLocalizations t) {
    final cubit = context.read<CapturesCubit>();
    final delete = TextButton(
        onPressed: () => cubit.discard(page.id), child: Text(t.pageDelete));
    OutlinedButton outlined(String label, VoidCallback onPressed) =>
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: onPressed,
          child: Text(label),
        );
    return switch (page.status) {
      CaptureStatus.ready => [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => context.push('/captures/${page.id}/review'),
            child: Text(t.pageReview),
          ),
          delete,
        ],
      CaptureStatus.failed => [
          if (page.errorCode == 'NOT_A_NOTEBOOK')
            outlined(t.pageShootAgain, () {
              cubit.discard(page.id);
              context.push('/capture');
            })
          else
            outlined(t.pageRetry, () => cubit.retry(page.id)),
          delete,
        ],
      CaptureStatus.waiting => [delete],
      CaptureStatus.committed => [
          TextButton(
              onPressed: () => _confirmUndo(context, t),
              child: Text(t.pageUndo)),
        ],
      _ => const [],
    };
  }

  Future<void> _confirmUndo(BuildContext context, AppLocalizations t) async {
    final cubit = context.read<CapturesCubit>();
    final sync = context.read<SyncCubit>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.pageUndoTitle),
        content: Text(t.pageUndoBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(t.pageUndo)),
        ],
      ),
    );
    if (yes == true) {
      await cubit.undo(page.id);
      sync.sync();
    }
  }
}
