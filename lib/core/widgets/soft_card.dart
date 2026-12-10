import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';

/// A white rounded card. [raised] adds the soft shadow of a card that sits on the green header.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.raised = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: raised
            ? const [
                BoxShadow(
                    color: Color(0x1A093628),
                    blurRadius: 20,
                    offset: Offset(0, 6))
              ]
            : null,
      ),
      child: child,
    );
  }
}
