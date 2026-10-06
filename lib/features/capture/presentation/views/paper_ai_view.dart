import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// "Paper AI": photograph a notebook page and the app reads it. Two tabs: the pages waiting for the vendor's review
/// (or still being read, or failed), and the pages already saved. Without push notifications, a page being read is
/// looked for again every few seconds while this tab is open.
class PaperAiView extends StatefulWidget {
  const PaperAiView({super.key});

  @override
  State<PaperAiView> createState() => _PaperAiViewState();
}

/// A page waits for the vendor until he has saved it (or dropped it).
bool _isWaiting(CapturePage p) =>
    p.status == CaptureStatus.queued ||
    p.status == CaptureStatus.processing ||
    p.status == CaptureStatus.ready ||
    p.status == CaptureStatus.failed;

class _PaperAiViewState extends State<PaperAiView> {
  static const _checkEvery = Duration(seconds: 6);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_checkEvery, (_) {
      if (!mounted) return;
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
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.brand),
              const SizedBox(width: 8),
              Text(t.navPaperAi),
            ],
          ),
          actions: [
            IconButton(
              tooltip: t.reviewGuideTooltip,
              icon: const Icon(Icons.help_outline),
              onPressed: () => context.push('/capture-guide'),
            ),
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: Center(child: SyncStatusChip()),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: t.paperAiWaiting),
              Tab(text: t.paperAiDone),
            ],
          ),
        ),
        // the operator can switch reading off: then the vendor is told, and nothing else is offered
        floatingActionButton: BlocBuilder<CashBookCubit, CashBookState>(
          builder: (context, cash) => cash.captureEnabled
              ? FloatingActionButton.extended(
                  onPressed: () => context.push('/capture'),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(t.paperAiShoot),
                )
              : const SizedBox.shrink(),
        ),
        body: BlocBuilder<CashBookCubit, CashBookState>(
          builder: (context, cash) {
            if (!cash.captureEnabled) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(t.errCaptureDisabled, textAlign: TextAlign.center),
                ),
              );
            }
            return BlocConsumer<CapturesCubit, CapturesState>(
              listenWhen: (a, b) =>
                  b.failureCode != null && a.failureCode != b.failureCode,
              listener: (context, state) =>
                  showToast(t.pageFailure(state.failureCode!)),
              builder: (context, state) {
                final pages = state.pages;
                if (pages == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return TabBarView(
                  children: [
                    _PagesList(
                      pages: [for (final p in pages) if (_isWaiting(p)) p],
                      busy: state.busy,
                      empty: t.paperAiWaitingEmpty,
                      showGuide: pages.isEmpty,
                      onUndo: (id) => _confirmUndo(context, id),
                    ),
                    _PagesList(
                      pages: [
                        for (final p in pages)
                          if (p.status == CaptureStatus.committed) p,
                      ],
                      busy: state.busy,
                      empty: t.paperAiDoneEmpty,
                      onUndo: (id) => _confirmUndo(context, id),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _PagesList extends StatelessWidget {
  const _PagesList({
    required this.pages,
    required this.busy,
    required this.empty,
    required this.onUndo,
    this.showGuide = false,
  });

  final List<CapturePage> pages;
  final Set<String> busy;
  final String empty;
  final bool showGuide;
  final void Function(String id) onUndo;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (pages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(empty, textAlign: TextAlign.center),
              if (showGuide) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/capture-guide'),
                  icon: const Icon(Icons.help_outline),
                  label: Text(t.paperAiHowToWrite),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      // room under the last page for the shoot button
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: pages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) => PageTile(
        page: pages[i],
        busy: busy.contains(pages[i].id),
        onUndo: () => onUndo(pages[i].id),
      ),
    );
  }
}

/// One page and where it stands. A saved page opens the entries it made.
class PageTile extends StatelessWidget {
  const PageTile(
      {super.key,
      required this.page,
      required this.busy,
      required this.onUndo});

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
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: page.status == CaptureStatus.committed
            ? () => context.push('/captures/${page.id}/entries',
                extra: t.pageOf(page.businessDate))
            : null,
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
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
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
