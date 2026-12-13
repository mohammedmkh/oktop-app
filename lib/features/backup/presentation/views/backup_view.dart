import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_state.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// «النسخ الاحتياطي»: what the server has, then one full copy of everything as a file.
class BackupView extends StatelessWidget {
  const BackupView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        title: Text(t.backupTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: BlocBuilder<BackupCubit, BackupState>(
          builder: (context, state) => Padding(
            padding: const EdgeInsets.all(16),
            child: switch (state) {
              BackupLoadingState() => _Preparing(state: state),
              BackupSuccessState() => _Ready(result: state.result),
              BackupFailureState() => _Start(failureCode: state.code),
              _ => const _Start(),
            },
          ),
        ),
      ),
    );
  }
}

class _Start extends StatelessWidget {
  const _Start({this.failureCode});

  final String? failureCode;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cubit = context.read<BackupCubit>();
    final network = failureCode == 'NETWORK_ERROR' || failureCode == 'TIMEOUT';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<SyncCubit, SyncState>(
          builder: (context, sync) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: sync.pending == 0
                    ? AppColors.brandSoft
                    : AppColors.accentSoft,
                borderRadius: BorderRadius.circular(14)),
            child: Text(
                sync.pending == 0
                    ? t.backupAllSent
                    : t.backupPending(sync.pending),
                style: const TextStyle(fontSize: 13.5, color: AppColors.ink)),
          ),
        ),
        const SizedBox(height: 14),
        Text(t.backupFullHint,
            style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
        if (failureCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(t.failureText(Failure(code: failureCode!)),
                style: const TextStyle(color: AppColors.expense)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => cubit.export(),
          child: Text(t.backupFull),
        ),
        if (network) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => cubit.export(phoneOnly: true),
            child: Text(t.backupPhoneOnly),
          ),
        ],
      ],
    );
  }
}

class _Preparing extends StatelessWidget {
  const _Preparing({required this.state});

  final BackupLoadingState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 18),
          Text(t.backupPreparing,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          if (state.total > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                    value: state.done / state.total, minHeight: 7)),
            const SizedBox(height: 8),
            Text(t.backupProgress(state.done, state.total),
                style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
          ],
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => context.read<BackupCubit>().cancel(),
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.result});

  final BackupResult result;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Column(
      children: [
        const Spacer(),
        const Icon(Icons.check_circle, size: 64, color: AppColors.income),
        const SizedBox(height: 12),
        Text(t.backupReady,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.income)),
        const SizedBox(height: 6),
        Text(t.backupCounts(result.people, result.entries),
            style: const TextStyle(fontSize: 13, color: AppColors.ink2)),
        if (!result.complete) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(12)),
            child: Text(t.backupPartial,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => SharePlus.instance.share(ShareParams(
              files: [XFile(result.path, mimeType: 'application/json')],
              subject: t.backupSubject,
              text: t.backupShareText,
            )),
            child: Text(t.backupShare),
          ),
        ),
        const SizedBox(height: 8),
        // a copy on the phone itself, for when the share menu offers no place to keep it
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.download_rounded),
            label: Text(t.backupSaveOnPhone),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final name = result.path.split(RegExp(r'[\\/]')).last;
              final where = await OpenLink.saveDownload(result.path,
                  name: name, mime: 'application/json');
              if (where == null) return;
              messenger.showSnackBar(SnackBar(
                  content: Text(where == 'picked'
                      ? t.backupSavedPicked
                      : t.backupSaved(where))));
            },
          ),
        ),
      ],
    );
  }
}
