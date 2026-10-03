import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/features/capture/presentation/capture_messages.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';

/// Photograph a notebook page: the phone checks it is a page before anything is sent anywhere.
class CaptureView extends StatelessWidget {
  const CaptureView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(CaptureMessages.title)),
      body: BlocConsumer<CaptureCubit, CaptureState>(
        listener: (context, state) {
          if (state is CaptureNeedsDecisionState) _askUser(context, state);
          if (state is CaptureFailureState) {
            showToast(CaptureMessages.failure(state.errMessage));
          }
        },
        builder: (context, state) {
          final cubit = context.read<CaptureCubit>();
          final busy = switch (state) {
            CaptureScanningState() => CaptureMessages.scanning,
            CaptureCheckingState() => CaptureMessages.checking,
            CapturePreparingState() => CaptureMessages.preparing,
            _ => null,
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: busy == null ? () => cubit.capture() : null,
                icon: const Icon(Icons.document_scanner),
                label: const Text(CaptureMessages.scan),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: busy == null
                    ? () => cubit.capture(fromGallery: true)
                    : null,
                icon: const Icon(Icons.photo_library),
                label: const Text(CaptureMessages.fromGallery),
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
                  CaptureMessages.ready,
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
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: const Text(CaptureMessages.doubtTitle),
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
            for (final d in state.check.doubts)
              Text('• ${CaptureMessages.doubt(d)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              cubit.useAnyway();
            },
            child: const Text(CaptureMessages.useAnyway),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              cubit.capture();
            },
            child: const Text(CaptureMessages.retake),
          ),
        ],
      ),
    );
  }
}
