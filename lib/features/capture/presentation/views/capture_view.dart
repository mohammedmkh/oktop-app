import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Photograph a notebook page: the phone checks it is a page before anything is sent anywhere, then the page is
/// sent for reading.
class CaptureView extends StatefulWidget {
  const CaptureView({super.key});

  @override
  State<CaptureView> createState() => _CaptureViewState();
}

class _CaptureViewState extends State<CaptureView> {
  /// How far back a page may be dated (the server's rule, in days).
  static const _maxDaysBack = 30;

  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day);
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool get _isToday {
    final now = DateTime.now();
    return _date == DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today.subtract(const Duration(days: _maxDaysBack)),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.captureTitle),
        actions: [
          IconButton(
            tooltip: t.reviewGuideTooltip,
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push('/capture-guide'),
          ),
        ],
      ),
      body: BlocConsumer<CaptureCubit, CaptureState>(
        listener: (context, state) {
          if (state is CaptureNeedsDecisionState) _askUser(context, state);
          if (state is CaptureFailureState) {
            showToast(t.failure(state.code));
          }
          if (state is CaptureUploadFailedState) {
            showToast(t.pageFailure(state.code));
          }
          if (state is CaptureUploadedState) {
            showToast(t.captureUploaded);
            // the page is read in the background: look for it right away and go to the pages list
            context.read<SyncCubit>().sync();
            context.pushReplacement('/captures');
          }
        },
        builder: (context, state) {
          final cubit = context.read<CaptureCubit>();
          final busy = switch (state) {
            CaptureScanningState() => t.captureScanning,
            CaptureCheckingState() => t.captureChecking,
            CapturePreparingState() => t.capturePreparing,
            CaptureUploadingState() => t.captureUploading,
            _ => null,
          };
          final page = switch (state) {
            CaptureReadyState() => state.page,
            CaptureUploadingState() => state.page,
            CaptureUploadFailedState() => state.page,
            _ => null,
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(t.captureDate),
                subtitle: Text(_isToday
                    ? '${t.captureDateToday}  •  ${_iso(_date)}'
                    : _iso(_date)),
                trailing: const Icon(Icons.edit_calendar_outlined),
                enabled: busy == null,
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: busy == null ? () => cubit.capture() : null,
                icon: const Icon(Icons.document_scanner),
                label: Text(t.captureScan),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: busy == null
                    ? () => cubit.capture(fromGallery: true)
                    : null,
                icon: const Icon(Icons.photo_library),
                label: Text(t.captureFromGallery),
              ),
              if (busy != null) ...[
                const SizedBox(height: 24),
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(busy, textAlign: TextAlign.center),
              ],
              if (page != null) ...[
                const SizedBox(height: 24),
                Text(
                  t.captureReady,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(page.path),
                      height: 320, fit: BoxFit.contain),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: busy == null
                      ? () => cubit.upload(businessDate: _iso(_date))
                      : null,
                  icon: Icon(state is CaptureUploadFailedState
                      ? Icons.refresh
                      : Icons.cloud_upload_outlined),
                  label: Text(state is CaptureUploadFailedState
                      ? t.captureUploadRetry
                      : t.captureUpload),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _askUser(BuildContext context, CaptureNeedsDecisionState state) {
    final cubit = context.read<CaptureCubit>();
    final t = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: Text(t.captureDoubtTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(state.path),
                  height: 160, fit: BoxFit.contain),
            ),
            const SizedBox(height: 12),
            for (final d in state.check.doubts) Text('• ${t.doubt(d)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              cubit.useAnyway();
            },
            child: Text(t.captureUseAnyway),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              cubit.capture();
            },
            child: Text(t.captureRetake),
          ),
        ],
      ),
    );
  }
}
