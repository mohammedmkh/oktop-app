import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// A tinted tile with a label and a big figure (what the customers owe, what came in this month...). Extra lines
/// under the figure carry other currencies, small.
class TotalTile extends StatelessWidget {
  const TotalTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    this.more = const [],
  });

  final String label;
  final String value;
  final Color color;
  final Color background;
  final List<String> more;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.ink2)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value,
                style: TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w700, color: color)),
          ),
          for (final m in more)
            Text(m,
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
