import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// «نسخة احتياطية»: writes the backup file and opens the share sheet (WhatsApp, Drive, Files…). [builder] draws the row
/// in the look of the screen it sits in; it gets `null` while the file is being written.
class BackupTile extends StatelessWidget {
  const BackupTile({super.key, required this.builder});

  final Widget Function(BuildContext context, VoidCallback? onTap) builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => getIt<BackupCubit>(),
      child: BlocConsumer<BackupCubit, BackupState>(
        listener: (context, state) async {
          if (state is BackupSuccessState) {
            await SharePlus.instance.share(ShareParams(
              files: [XFile(state.path, mimeType: 'application/json')],
              subject: t.backupSubject,
              text: t.backupShareText,
            ));
          } else if (state is BackupFailureState) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t.backupFailed)));
          }
        },
        builder: (context, state) => builder(
          context,
          state is BackupLoadingState
              ? null
              : () => context.read<BackupCubit>().export(),
        ),
      ),
    );
  }
}
