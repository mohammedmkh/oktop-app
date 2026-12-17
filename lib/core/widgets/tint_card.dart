import 'package:flutter/material.dart';

/// A card with a soft color wash and a thin edge of the same hue (the summary at the top of a screen).
class TintCard extends StatelessWidget {
  const TintCard({
    super.key,
    required this.child,
    required this.color,
    required this.edge,
    this.padding = const EdgeInsets.fromLTRB(18, 16, 18, 16),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.radius = 22,
  });

  final Widget child;
  final Color color;
  final Color edge;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [color, Color.lerp(color, Colors.white, .55)!]),
        border: Border.all(color: edge),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
