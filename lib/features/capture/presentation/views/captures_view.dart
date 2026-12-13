import 'dart:async';

import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/capture/presentation/widgets/page_card.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/widgets/sync_status_chip.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The photograph tab, shown only where the operator switched it on: the pages waiting for the vendor (still being
/// sent or read, ready, or refused) and the saved ones.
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
    _timer = Timer.periodic(_checkEvery, (_) async {
      if (!mounted) return;
      final cubit = context.read<CapturesCubit>();
      final pages = cubit.state.pages ?? const <CapturePage>[];
      if (pages.any((p) => p.status == CaptureStatus.waiting)) {
        await cubit.sendWaiting();
      }
      // no push notifications: a page being read is looked for again while the app is open
      if (mounted && cubit.state.hasPageInProgress) {
        context.read<SyncCubit>().sync();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: BlocConsumer<CapturesCubit, CapturesState>(
        listenWhen: (a, b) =>
            b.failureCode != null && a.failureCode != b.failureCode,
        listener: (context, state) =>
            showToast(t.pageFailure(state.failureCode!)),
        builder: (context, state) {
          final pages = state.pages;
          final daily = state.daily;
          return Scaffold(
            appBar: AppBar(
              title: Text(t.captureHomeTitle),
              actions: [
                if (daily != null)
                  Center(
                    child: Text(t.captureRemaining(daily.left, daily.limit),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.white70)),
                  ),
                const Padding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: 12),
                  child: Center(child: SyncStatusChip()),
                ),
              ],
              bottom: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: AppColors.accent,
                tabs: [
                  Tab(text: t.paperAiWaiting),
                  Tab(text: t.paperAiDone),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => context.push('/capture'),
              icon: const Icon(Icons.photo_camera),
              label: Text(t.captureScan),
            ),
            body: pages == null
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(children: [
                    _List(
                      pages: [
                        for (final p in pages)
                          if (const {
                            CaptureStatus.waiting,
                            CaptureStatus.queued,
                            CaptureStatus.processing,
                            CaptureStatus.ready,
                            CaptureStatus.failed,
                          }.contains(p.status))
                            p
                      ],
                      busy: state.busy,
                      empty: t.paperAiWaitingEmpty,
                    ),
                    _List(
                      pages: [
                        for (final p in pages)
                          if (p.status == CaptureStatus.committed) p
                      ],
                      busy: state.busy,
                      empty: t.paperAiDoneEmpty,
                    ),
                  ]),
          );
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.pages, required this.busy, required this.empty});

  final List<CapturePage> pages;
  final Set<String> busy;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (pages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(empty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.separated(
      // room under the last page for the shoot button
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: pages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) =>
          PageCard(page: pages[i], busy: busy.contains(pages[i].id)),
    );
  }
}
