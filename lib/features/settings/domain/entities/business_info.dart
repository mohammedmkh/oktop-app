/// What the settings screen shows about the business and the app. Read from the phone.
class BusinessInfo {
  const BusinessInfo({
    required this.name,
    required this.ledgerType,
    required this.currency,
    required this.localWindowDays,
    required this.appVersion,
    this.supportWhatsapp = '',
    this.monthlyDebtLimit = 0,
    this.currencyExponent = 2,
    this.currencies = const [],
  });

  /// Every currency the business works in (the operator's switch decides them), its own first.
  final List<String> currencies;

  /// Decimals of the business currency (2 for ILS, 3 for JOD).
  final int currencyExponent;

  /// The most a customer may take on credit in a calendar month, in minor units of the business currency; 0 = none. A
  /// warning on the phone, never a refusal.
  final int monthlyDebtLimit;

  /// The platform's support number on WhatsApp (the operator sets it); empty = none.
  final String supportWhatsapp;

  final String name;

  /// `payments`, `debts`, or `null` before the ledger is set up.
  final String? ledgerType;

  /// The business currency.
  final String currency;
  final int localWindowDays;
  final String appVersion;
}
