import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// After «متابعة بدون تحديث»: one line on every tab until the download has finished, with a button to go on with it.
class CatchUpBanner extends StatelessWidget {
  const CatchUpBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<SyncCubit, SyncState>(
      buildWhen: (a, b) =>
          a.catchUpSkipped != b.catchUpSkipped || a.catchUp != b.catchUp,
      builder: (context, state) {
        if (!state.catchUpSkipped || state.catchUp == null) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
          decoration: BoxDecoration(
            color: AppColors.payableSoft,
            border: Border.all(color: AppColors.accentSoft),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 18, color: AppColors.payable),
              const SizedBox(width: 8),
              Expanded(
                child: Text(t.catchUpStale,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
              ),
              TextButton(
                onPressed: () {
                  final cubit = context.read<SyncCubit>();
                  cubit.resumeCatchUp();
                  cubit.sync();
                },
                child: Text(t.catchUpResume),
              ),
            ],
          ),
        );
      },
    );
  }
}
