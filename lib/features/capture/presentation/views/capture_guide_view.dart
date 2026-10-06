import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// How to write the notebook so the reading knows what each line is: the few words that move a line to expenses,
/// debts or repayments, and that everything else is cash income with a note.
class CaptureGuideView extends StatelessWidget {
  const CaptureGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.guideTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.guideIntro, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            // a real page, written by hand: tap to see it larger
            GestureDetector(
              onTap: () => _showExample(context),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/capture_guide_example.jpg',
                  fit: BoxFit.fitWidth,
                  semanticLabel: t.guideExampleCaption,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(t.guideExampleCaption,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            _Rule(
              icon: Icons.add_circle_outline,
              color: AppColors.income,
              title: t.guideIncomeTitle,
              body: t.guideIncomeBody,
            ),
            _Rule(
              icon: Icons.remove_circle_outline,
              color: AppColors.expense,
              title: t.guideExpenseTitle,
              body: t.guideExpenseBody,
            ),
            _Rule(
              icon: Icons.menu_book_outlined,
              color: AppColors.accent,
              title: t.guideDebtTitle,
              body: t.guideDebtBody,
            ),
            _Rule(
              icon: Icons.payments_outlined,
              color: AppColors.brand,
              title: t.guideRepaymentTitle,
              body: t.guideRepaymentBody,
            ),
            _Rule(
              icon: Icons.currency_exchange,
              color: Colors.grey.shade700,
              title: t.guideCurrencyTitle,
              body: t.guideCurrencyBody,
            ),
            const SizedBox(height: 8),
            Text(t.guideAfter,
                style: TextStyle(color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}

void _showExample(BuildContext context) => showDialog<void>(
      context: context,
      builder: (dialog) => Dialog.fullscreen(
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Image.asset('assets/images/capture_guide_example.jpg'),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialog),
                ),
              ),
            ),
          ],
        ),
      ),
    );

class _Rule extends StatelessWidget {
  const _Rule({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: color, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(body),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
