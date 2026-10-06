import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oktop_app/core/errors/limit_info.dart';
import 'package:oktop_app/core/functions/custom_toast.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// What a vendor sees at the entries limit of the free plan: the reason, and the operator's WhatsApp number to copy
/// (payment and the upgrade are arranged outside the app).
class LimitReachedCard extends StatelessWidget {
  const LimitReachedCard({super.key, required this.info});

  final LimitInfo info;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Card(
      color: AppColors.accent.withValues(alpha: 0.10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_outline, color: AppColors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(t.limitContactTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.errEntriesLimit(info.limit)),
            const SizedBox(height: 8),
            if (info.whatsapp.isEmpty)
              Text(t.limitContactNoNumber)
            else
              Row(
                children: [
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text('+${info.whatsapp}',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44)),
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: '+${info.whatsapp}'));
                      if (context.mounted) showToast(t.limitNumberCopied);
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(t.limitCopyNumber),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
