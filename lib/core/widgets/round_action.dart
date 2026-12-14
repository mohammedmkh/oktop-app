import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// A small square icon with its label under it (call, reminder, reports...), with an optional count badge.
class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.brand,
    this.background = AppColors.brandSoft,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color background;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: off ? AppColors.background : background,
                      borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon,
                      color: off ? AppColors.ink2.withValues(alpha: .4) : color,
                      size: 22),
                ),
                if (badge > 0)
                  PositionedDirectional(
                    top: -5,
                    end: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                          color: AppColors.expense,
                          borderRadius: BorderRadius.circular(9)),
                      child: Text('$badge',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.ink2)),
          ],
        ),
      ),
    );
  }
}
