import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/capture/presentation/capture_texts.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Photograph a notebook page and send it to be read. The server does the reading and says when the picture is not
/// a notebook page.
class CaptureView extends StatelessWidget {
  const CaptureView({super.key});

  /// How far back a page may be dated (the server's rule, in days).
  static const _maxDaysBack = 30;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.captureTitle)),
      body: BlocConsumer<CaptureCubit, CaptureState>(
        listener: (context, state) {
          if (state.failureCode != null) {
            showToast(t.pageFailure(state.failureCode!));
          }
          if (state.sent != null) {
            showToast(state.sent! ? t.captureUploaded : t.captureKeptOffline);
            context.read<SyncCubit>().sync();
            context.pop();
          }
        },
        builder: (context, state) {
          final cubit = context.read<CaptureCubit>();
          final path = state.path;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (path != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(path), height: 340),
                ),
                const SizedBox(height: 12),
                _DateRow(state: state, maxDaysBack: _maxDaysBack),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: state.busy ? null : cubit.send,
                  child: state.busy
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(t.captureUpload),
                ),
                const SizedBox(height: 8),
              ],
              if (path == null)
                FilledButton.icon(
                  onPressed: () => cubit.pick(fromGallery: false),
                  icon: const Icon(Icons.photo_camera),
                  label: Text(t.captureScan),
                )
              else
                OutlinedButton(
                  onPressed:
                      state.busy ? null : () => cubit.pick(fromGallery: false),
                  child: Text(t.captureRetake),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed:
                    state.busy ? null : () => cubit.pick(fromGallery: true),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(t.captureFromGallery),
              ),
              const SizedBox(height: 8),
              Text(t.captureHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.voided)),
            ],
          );
        },
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.state, required this.maxDaysBack});

  final CaptureState state;
  final int maxDaysBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final date = state.date;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: Text(t.captureDate),
      trailing: Text(
          DateUtils.isSameDay(date, now)
              ? t.captureDateToday
              : '${date.day}/${date.month}/${date.year}',
          style: Theme.of(context).textTheme.titleMedium),
      enabled: !state.busy,
      onTap: () async {
        final today = DateUtils.dateOnly(now);
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: today.subtract(Duration(days: maxDaysBack)),
          lastDate: today,
        );
        if (picked != null && context.mounted) {
          context.read<CaptureCubit>().setDate(picked);
        }
      },
    );
  }
}
