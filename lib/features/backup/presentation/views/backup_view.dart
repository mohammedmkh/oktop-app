import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/errors/failure_texts.dart';
import 'package:oktop_app/core/functions/open_link.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// «النسخ الاحتياطي»: everything as a file, a table to read or the system's own; it works with no connection.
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

class _Start extends StatefulWidget {
  const _Start({this.failureCode});

  final String? failureCode;

  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  var _format = BackupFormat.excel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final failureCode = widget.failureCode;
    Widget choice(BackupFormat format, String title, String hint) =>
        RadioListTile<BackupFormat>(
          contentPadding: EdgeInsets.zero,
          value: format,
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(hint,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RadioGroup<BackupFormat>(
          groupValue: _format,
          onChanged: (v) => setState(() => _format = v ?? _format),
          child: Column(children: [
            choice(BackupFormat.excel, t.backupExcel, t.backupExcelHint),
            choice(BackupFormat.json, t.backupJson, t.backupJsonHint),
          ]),
        ),
        if (failureCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(t.failureText(Failure(code: failureCode)),
                style: const TextStyle(color: AppColors.expense)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () =>
              context.read<BackupCubit>().export(format: _format),
          child: Text(t.backupExport),
        ),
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
            child: Text(t.backupPartial(result.since ?? ''),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
        ],
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => SharePlus.instance.share(ShareParams(
              files: [XFile(result.path, mimeType: result.mime)],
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
                  name: name, mime: result.mime);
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
