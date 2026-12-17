import 'package:flutter/material.dart';

/// The colors of the app, in one place (Zadah's notebook palette, the green of the icon). Green and red carry money:
/// red is a debt outside (owed to the vendor, or money that went out), green is money that came in. Amber is what the
/// vendor owes his traders. Everything else is the brand green and calm greys.
abstract class AppColors {
  /// The brand: headers, the main buttons and the active tab (the icon's deep green).
  static const Color brand = Color(0xFF0B6B4E);
  static const Color brandDark = Color(0xFF07523B);

  /// A light wash of the brand, behind icons and the active tab.
  static const Color brandSoft = Color(0xFFE6F2EE);

  /// Behind every screen.
  static const Color background = Color(0xFFF4F7F6);

  /// Cards and sheets.
  static const Color card = Colors.white;

  /// Lines between rows and around fields.
  static const Color line = Color(0xFFE7ECEA);

  /// Text: main, secondary, faint.
  static const Color ink = Color(0xFF14211C);
  static const Color ink2 = Color(0xFF5B6B65);
  static const Color ink3 = Color(0xFF93A29C);

  /// Money that came in (a repayment, cash income).
  static const Color income = Color(0xFF13915F);
  static const Color incomeSoft = Color(0xFFE4F5EC);

  /// A debt outside, or money that went out.
  static const Color expense = Color(0xFFD9483B);
  static const Color expenseSoft = Color(0xFFFCECEA);

  /// What the vendor owes his traders.
  static const Color payable = Color(0xFFB86E00);
  static const Color payableSoft = Color(0xFFFFF4E0);

  /// Soft washes with a thin edge for the summary cards: green (money in, the notebook), red (debts), amber (traders).
  static const Color tintGreen = Color(0xFFEAF4F0);
  static const Color tintGreenEdge = Color(0xFFD3E7DF);
  static const Color tintRed = Color(0xFFFBEEEC);
  static const Color tintRedEdge = Color(0xFFF2D6D2);
  static const Color tintAmber = Color(0xFFFBF0DD);
  static const Color tintAmberEdge = Color(0xFFF0DDB8);

  /// Highlights and things that need a look (late payers).
  static const Color accent = Color(0xFFE8A317);
  static const Color accentSoft = Color(0xFFFFF3D6);

  /// WhatsApp's own green, on its buttons only.
  static const Color whatsapp = Color(0xFF128C4B);
  static const Color whatsappSoft = Color(0xFFE7F8EE);

  /// The seed of the Material color scheme (the brand).
  static const Color seed = brand;

  // What a transaction's state looks like, everywhere.
  static const Color confirmed = income;
  static const Color unconfirmed = accent;
  static const Color debt = expense;
  static const Color voided = Color(0xFF6B7280);

  /// Soft backgrounds of the initials circles, picked by the name so a person keeps his color.
  static const List<(Color, Color)> avatars = [
    (Color(0xFFE3F0FF), Color(0xFF2563B8)),
    (Color(0xFFFFF1DC), Color(0xFFB4690E)),
    (Color(0xFFEDE7FF), Color(0xFF6A48C8)),
    (Color(0xFFE4F5EC), Color(0xFF13804F)),
    (Color(0xFFFDE8EF), Color(0xFFB83265)),
  ];
}
