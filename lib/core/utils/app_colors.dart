import 'package:flutter/material.dart';

/// The colors of the app, in one place. Change [seed] to change the whole identity: Material 3 derives every other
/// color (light and dark) from it. The status colors do not follow the brand, so a status always reads the same.
abstract class AppColors {
  /// The brand color (indigo).
  static const Color seed = Color(0xFF3B5BDB);

  // What a transaction's state looks like, everywhere.
  static const Color confirmed = Color(0xFF1E8E4E);
  static const Color unconfirmed = Color(0xFFB7791F);
  static const Color debt = Color(0xFFC62828);
  static const Color voided = Color(0xFF6B7280);
}
