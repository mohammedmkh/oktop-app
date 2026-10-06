/// A currency the vendor can pick.
class CurrencyChoice {
  const CurrencyChoice({
    required this.code,
    required this.symbol,
    required this.exponent,
    required this.label,
  });

  final String code;
  final String symbol;

  /// Decimals of the currency (ILS 2, JOD 3).
  final int exponent;
  final String label;
}

/// The most currencies one business may work in.
const maxBusinessCurrencies = 3;

/// The currencies of the business: the ones the platform offers, the ones the vendor chose (the default first).
class CurrencySettings {
  const CurrencySettings({required this.available, required this.chosen});

  /// Every currency the platform has enabled.
  final List<CurrencyChoice> available;

  /// What the vendor works in, the default first. Never empty once the business is known.
  final List<String> chosen;

  String get defaultCode => chosen.isEmpty ? '' : chosen.first;

  bool get several => chosen.length > 1;

  int exponentOf(String code) {
    for (final c in available) {
      if (c.code == code) return c.exponent;
    }
    return 2;
  }

  String symbolOf(String code) {
    for (final c in available) {
      if (c.code == code) return c.symbol;
    }
    return code;
  }
}
