import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_state.dart';
import 'package:oktop_app/features/auth/presentation/cubit/logout_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// «جارٍ تحديث دفترك»: covers the app while a big download runs, so the vendor never acts on an old balance. A phone with
/// nothing on it has no way round it (only signing out); a phone that has its notebook may go on with what it has.
class CatchUpView extends StatelessWidget {
  const CatchUpView({super.key, required this.state});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = state.catchUp!;
    final total = p.total;
    final value =
        total == null || total == 0 ? null : (p.done / total).clamp(0.0, 1.0);
    final stopped =
        state.phase != SyncPhase.syncing && state.phase != SyncPhase.idle;
    final digits = NumberFormat.decimalPattern('en');
    final (String, String)? alert = switch (state.phase) {
      SyncPhase.serverDown => (t.catchUpServerTitle, t.catchUpServerBody),
      SyncPhase.offline => (t.catchUpOfflineTitle, t.catchUpOfflineBody),
      SyncPhase.failed => (
          t.catchUpFailedTitle,
          t.catchUpFailedBody(state.failureCode ?? '')
        ),
      _ => null,
    };
    final color = stopped ? AppColors.accent : AppColors.brand;

    return Scaffold(
      backgroundColor: AppColors.card,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: [
              const SizedBox(height: 56),
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(22)),
                child: const Icon(Icons.menu_book_rounded,
                    size: 38, color: AppColors.brand),
              ),
              const SizedBox(height: 18),
              Text(t.catchUpTitle,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              const SizedBox(height: 6),
              Text(t.catchUpSub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.ink2, height: 1.7)),
              const SizedBox(height: 26),
              Text(value == null ? '' : '${(value * 100).floor()}%',
                  style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: stopped ? AppColors.ink3 : AppColors.brand)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: stopped ? (value ?? 0) : value,
                  minHeight: 10,
                  color: color,
                  backgroundColor: AppColors.brandSoft,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      total == null
                          ? (p.done == 0
                              ? t.catchUpPreparing
                              : t.catchUpCountOnly(digits.format(p.done)))
                          : t.catchUpCount(
                              digits.format(p.done), digits.format(total)),
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.ink2),
                    ),
                  ),
                  Text(stopped ? t.catchUpPaused : _eta(t),
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.ink2)),
                ],
              ),
              if (alert != null) ...[
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: AppColors.payableSoft,
                    border: Border.all(color: AppColors.accentSoft),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(alert.$1,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.payable)),
                      const SizedBox(height: 2),
                      Text(alert.$2,
                          style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.payable,
                              height: 1.6)),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (stopped) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.read<SyncCubit>().sync(),
                    child: Text(t.catchUpRetry),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: p.firstRun
                      ? const _SignOut()
                      : OutlinedButton(
                          onPressed: () =>
                              context.read<SyncCubit>().skipCatchUp(),
                          child: Text(t.catchUpSkip),
                        ),
                ),
                if (!p.firstRun) ...[
                  const SizedBox(height: 8),
                  Text(t.catchUpSkipHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.ink3, height: 1.7)),
                ],
              ] else
                Text(t.catchUpFoot,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.ink3, height: 1.8)),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }

  /// The time left, from the pace so far.
  String _eta(AppLocalizations t) {
    final p = state.catchUp!;
    final started = state.catchUpStartedAt;
    final total = p.total;
    if (started == null || total == null || p.done == 0) return '';
    final spent = DateTime.now().difference(started).inSeconds;
    final left = spent * (total - p.done) / p.done;
    if (left < 60) return t.catchUpEtaLess;
    return t.catchUpEta((left / 60).ceil());
  }
}

/// A phone with nothing on it has one way out of the download screen: signing out (another account, say).
class _SignOut extends StatelessWidget {
  const _SignOut();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<LogoutCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccessState) context.go('/login');
      },
      builder: (context, state) => OutlinedButton(
        onPressed: state is LoginLoadingState
            ? null
            : () => context.read<LogoutCubit>().logout(),
        child: Text(t.settingsLogout),
      ),
    );
  }
}
