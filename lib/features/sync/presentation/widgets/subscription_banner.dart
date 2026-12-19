import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/presentation/cubit/subscription_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// One slim line when the subscription is about to end, on its last day of recording, or over; nothing otherwise.
class SubscriptionBanner extends StatelessWidget {
  const SubscriptionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    String? textOf(SubscriptionAccess access) => switch (access.stage) {
          SubscriptionStage.ok => null,
          SubscriptionStage.ending => access.daysLeft == 0
              ? t.subscriptionEndsToday
              : t.subscriptionEndsIn(access.daysLeft),
          SubscriptionStage.grace =>
            t.subscriptionGrace(dates.formatMediumDate(access.writeUntil!)),
          SubscriptionStage.ended => t.errSubscriptionInactive,
        };
    return BlocConsumer<SubscriptionCubit, SubscriptionAccess>(
      listener: (context, access) => context.read<SubscriptionCubit>().schedule(
            title: t.subscriptionNoticeTitle,
            soonBody: t.subscriptionSoonBody(SubscriptionAccess.warnDays),
            todayBody: t.subscriptionTodayBody,
            stoppedBody: t.subscriptionStoppedBody,
            renewedBody: t.subscriptionRenewedBody,
            nowBody:
                access.blocked ? t.subscriptionStoppedBody : textOf(access),
          ),
      builder: (context, access) {
        final text = textOf(access);
        if (text == null) return const SizedBox.shrink();
        final soft = access.stage == SubscriptionStage.ending;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: soft ? AppColors.accentSoft : AppColors.expenseSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(soft ? Icons.schedule : Icons.lock_clock_outlined,
                  size: 18,
                  color: soft ? AppColors.payable : AppColors.expense),
              const SizedBox(width: 8),
              Expanded(
                child: Text(text,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
              ),
            ],
          ),
        );
      },
    );
  }
}
