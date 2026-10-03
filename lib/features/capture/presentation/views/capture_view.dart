import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Photograph a notebook page: the phone checks it is a page before anything is sent anywhere.
class CaptureView extends StatelessWidget {
  const CaptureView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.captureTitle)),
      body: BlocConsumer<CaptureCubit, CaptureState>(
        listener: (context, state) {
          if (state is CaptureNeedsDecisionState) _askUser(context, state);
          if (state is CaptureFailureState) {
            showToast(t.failure(state.code));
          }
        },
        builder: (context, state) {
          final cubit = context.read<CaptureCubit>();
          final busy = switch (state) {
            CaptureScanningState() => t.captureScanning,
            CaptureCheckingState() => t.captureChecking,
            CapturePreparingState() => t.capturePreparing,
            _ => null,
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
              if (state is CaptureReadyState) ...[
                const SizedBox(height: 24),
                Text(
                  t.captureReady,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${(state.page.sizeBytes / 1024).round()}KB  •  ${state.page.width}x${state.page.height}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(state.page.path),
                      height: 360, fit: BoxFit.contain),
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
