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

  /// The paper look of the debts book: cream behind, warm cards and lines, a deep green card with a gold figure (a warm
  /// brown one for what the vendor owes).
  static const Color paper = Color(0xFFF8F2E8);
  static const Color paperCard = Color(0xFFFFFAF3);
  static const Color paperLine = Color(0xFFECE2D1);
  static const Color paperField = Color(0xFFF1E9DA);
  static const Color deep = Color(0xFF22463A);
  static const Color heroStart = Color(0xFF2B5446);
  static const Color heroEnd = Color(0xFF1B372E);
  static const Color heroOweStart = Color(0xFF7A5524);
  static const Color heroOweEnd = Color(0xFF543815);
  static const Color gold = Color(0xFFF0CD85);

  /// The chosen line on a sheet of the debts book.
  static const Color deepSoft = Color(0xFFE6EFE8);

  /// Money in and money late, on the dark card.
  static const Color onHeroIncome = Color(0xFF6FE0A4);
  static const Color onHeroLate = Color(0xFFFF8D85);

  /// Solid circles of the initials in the debts book, picked by the name.
  static const List<Color> solidAvatars = [
    Color(0xFFA5773A),
    Color(0xFF96594A),
    Color(0xFF6F5CB5),
    Color(0xFF3D7F86),
  ];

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
