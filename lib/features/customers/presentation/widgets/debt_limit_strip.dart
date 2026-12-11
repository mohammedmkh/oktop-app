import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// The colours of a [DebtLimitLevel]: green below 80%, amber from 80%, red at the limit and above.
({Color ink, Color soft, Color bar}) debtLimitColors(DebtLimitLevel level) =>
    switch (level) {
      DebtLimitLevel.reached => (
          ink: AppColors.expense,
          soft: AppColors.expenseSoft,
          bar: AppColors.expense
        ),
      DebtLimitLevel.near => (
          ink: AppColors.payable,
          soft: AppColors.payableSoft,
          bar: AppColors.accent
        ),
      _ => (
          ink: AppColors.income,
          soft: AppColors.incomeSoft,
          bar: AppColors.income
        ),
    };

/// One thin line on a customer's page: how much of this month's debt limit he used. At 100% it stays 100% and turns red
/// with a short note. Nothing shows when there is no limit or he took nothing this month.
class DebtLimitStrip extends StatelessWidget {
  const DebtLimitStrip({super.key, required this.person});

  final CustomerItem person;

  @override
  Widget build(BuildContext context) {
    final used = person.limitUsed;
    if (used == null) return const SizedBox.shrink();
    final t = AppLocalizations.of(context)!;
    final c = debtLimitColors(person.limitLevel);
    String money(int v) => Money.show(v,
        exponent: person.limitExponent, currency: person.limitCurrency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
              color: c.soft, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Text(t.debtLimitStrip,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink2)),
              const SizedBox(width: 9),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: used,
                    minHeight: 5,
                    color: c.bar,
                    backgroundColor: Colors.black.withValues(alpha: 0.09),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Text('${money(person.monthTaken)} / ${money(person.monthLimit)}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: c.ink)),
              const SizedBox(width: 8),
              // at the limit it stays 100%, however far above it he went
              Text('${person.limitPercent.clamp(0, 100)}%',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: c.ink)),
            ],
          ),
        ),
        if (person.limitLevel == DebtLimitLevel.reached)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, top: 5),
            child: Text('⚠ ${t.debtLimitReachedNote}',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: c.ink)),
          ),
      ],
    );
  }
}
