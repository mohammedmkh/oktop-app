import 'package:flutter/material.dart';

/// The colors of the app, in one place (the brand's palette). Green and red are used only for money: an amount that came in
/// or went out. Everything else is the brand purple, the soft background and a warm accent, so the screens stay calm.
abstract class AppColors {
  /// The brand: headers, the main buttons and the active tab (deep royal purple).
  static const Color brand = Color(0xFF581C87);

  /// Behind every screen (a clean off-white).
  static const Color background = Color(0xFFF8FAFC);

  /// Money that came in or a positive figure (emerald).
  static const Color income = Color(0xFF10B981);

  /// Money that went out or a negative figure (warm red).
  static const Color expense = Color(0xFFEF4444);

  /// Highlights and things that need a look (warm bronze).
  static const Color accent = Color(0xFFD97706);

  /// The seed of the Material color scheme (the brand).
  static const Color seed = brand;

  // What a transaction's state looks like, everywhere.
  static const Color confirmed = income;
  static const Color unconfirmed = accent;
  static const Color debt = expense;
  static const Color voided = Color(0xFF6B7280);
}
