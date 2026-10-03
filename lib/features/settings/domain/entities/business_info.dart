/// What the settings screen shows about the business and the app. Read from the phone.
class BusinessInfo {
  const BusinessInfo({
    required this.name,
    required this.ledgerType,
    required this.currency,
    required this.localWindowDays,
    required this.appVersion,
  });

  final String name;

  /// `payments`, `debts`, or `null` before the ledger is set up.
  final String? ledgerType;

  /// The business currency.
  final String currency;
  final int localWindowDays;
  final String appVersion;
}
