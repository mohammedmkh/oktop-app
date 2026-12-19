import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// A person's first letter in a soft rounded square; the color comes from the name, so a person keeps it.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar(
      {super.key,
      required this.name,
      this.size = 44,
      this.soft = false,
      this.solid = false,
      this.trader = false});

  /// A plain circle in one tone (green, or amber for a trader) instead of the colored square.
  final bool soft;
  final bool trader;

  /// A full circle of a warm color with a white letter (the debts book).
  final bool solid;

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '؟' : trimmed.characters.first;
    final (bg, fg) =
        AppColors.avatars[trimmed.hashCode.abs() % AppColors.avatars.length];
    if (solid) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.solidAvatars[
                trimmed.hashCode.abs() % AppColors.solidAvatars.length],
            shape: BoxShape.circle),
        child: Text(letter,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.4)),
      );
    }
    if (soft) {
      final c = trader ? AppColors.payable : AppColors.brand;
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: trader ? AppColors.payableSoft : AppColors.brandSoft,
            shape: BoxShape.circle),
        child: Text(letter,
            style: TextStyle(
                color: c, fontWeight: FontWeight.w600, fontSize: size * 0.38)),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(size * 0.32)),
      child: Text(letter,
          style: TextStyle(
              color: fg, fontWeight: FontWeight.w700, fontSize: size * 0.4)),
    );
  }
}
