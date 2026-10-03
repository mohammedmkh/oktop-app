import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The photographed pages and where each stands. Without push notifications, a page being read is looked for again
/// every few seconds while this screen is open.
class CapturesView extends StatefulWidget {
  const CapturesView({super.key});

  @override
  State<CapturesView> createState() => _CapturesViewState();
}

class _CapturesViewState extends State<CapturesView> {
  static const _checkEvery = Duration(seconds: 6);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_checkEvery, (_) {
      if (context.read<CapturesCubit>().state.hasPageInProgress) {
        context.read<SyncCubit>().sync();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _confirmUndo(BuildContext context, String id) async {
    final t = AppLocalizations.of(context)!;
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
      await cubit.undo(id);
      sync.sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.pagesTitle),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: Center(child: SyncStatusChip()),
          ),
        ],
      ),
      body: BlocConsumer<CapturesCubit, CapturesState>(
        listenWhen: (a, b) =>
            b.failureCode != null && a.failureCode != b.failureCode,
        listener: (context, state) =>
            showToast(t.pageFailure(state.failureCode!)),
        builder: (context, state) {
          final pages = state.pages;
          if (pages == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (pages.isEmpty) return Center(child: Text(t.pagesEmpty));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _PageTile(
              page: pages[i],
              busy: state.busy.contains(pages[i].id),
              onUndo: () => _confirmUndo(context, pages[i].id),
            ),
          );
        },
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile(
      {required this.page, required this.busy, required this.onUndo});

  final CapturePage page;
  final bool busy;
  final VoidCallback onUndo;

  Color _color(BuildContext context) => switch (page.status) {
        CaptureStatus.committed => AppColors.confirmed,
        CaptureStatus.failed => AppColors.debt,
        CaptureStatus.ready => Theme.of(context).colorScheme.primary,
        CaptureStatus.undone || CaptureStatus.discarded => AppColors.voided,
        _ => AppColors.unconfirmed,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final color = _color(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.pageOf(page.businessDate),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (page.status.inProgress)
                        const Padding(
                          padding: EdgeInsetsDirectional.only(end: 8),
                          child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                      Text(t.pageStatus(page.status),
                          style: TextStyle(
                              color: color, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            if (busy)
              const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2))
            else
              ..._actions(context, t),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, AppLocalizations t) =>
      switch (page.status) {
        CaptureStatus.ready => [
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => context.push('/captures/${page.id}/review'),
              child: Text(t.pageReview),
            ),
          ],
        CaptureStatus.failed => [
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => context.read<CapturesCubit>().retry(page.id),
              child: Text(t.pageRetry),
            ),
          ],
        CaptureStatus.committed => [
            TextButton(onPressed: onUndo, child: Text(t.pageUndo)),
          ],
        _ => const [],
      };
}
