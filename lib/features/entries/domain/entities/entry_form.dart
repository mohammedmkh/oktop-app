/// A column of the ledger as the entry form uses it.
class FormColumn {
  const FormColumn({
    required this.key,
    required this.systemKey,
    required this.label,
    required this.required,
  });

  /// Stable key: the system key, or `col_xxxxxxxx` for an extra text column.
  final String key;

  /// `name`, `phone`, `amount`, `channel`, `note`, `date`; `null` = an extra text column.
  final String? systemKey;
  final String label;
  final bool required;
}

class CurrencyOption {
  const CurrencyOption(
      {required this.code, required this.symbol, required this.exponent});

  final String code;
  final String symbol;

  /// Decimals of the currency (ILS 2, JOD 3).
  final int exponent;
}

class ChannelOption {
  const ChannelOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// What the entry form needs to know about the vendor's ledger. Read from the phone.
class EntryFormContext {
  const EntryFormContext({
    required this.debts,
    required this.showTime,
    required this.columns,
    required this.channels,
    required this.currencies,
    required this.currency,
    this.lastRates = const {},
  });

  /// A debts ledger: entries are a customer's debts and repayments, in the business currency only.
  final bool debts;
  final bool showTime;

  /// Visible columns in ledger order.
  final List<FormColumn> columns;
  final List<ChannelOption> channels;
  final List<CurrencyOption> currencies;

  /// The business currency (the default, and the only one in a debts ledger).
  final String currency;

  /// The last rate typed for each foreign currency, offered again.
  final Map<String, String> lastRates;

  bool shows(String systemKey) => columns.any((c) => c.systemKey == systemKey);

  List<FormColumn> get extraColumns => [
        for (final c in columns)
          if (c.systemKey == null) c
      ];

  FormColumn? column(String systemKey) {
    for (final c in columns) {
      if (c.systemKey == systemKey) return c;
    }
    return null;
  }

  int exponentOf(String code) {
    for (final c in currencies) {
      if (c.code == code) return c.exponent;
    }
    return 2;
  }
}

/// A new entry typed by the vendor.
class NewEntry {
  const NewEntry({
    required this.businessDate,
    required this.amount,
    required this.currency,
    this.occurredAt,
    this.name = '',
    this.phone = '',
    this.contactId,
    this.channelId,
    this.status = 'confirmed',
    this.note = '',
    this.fields = const {},
    this.entryKind = 'payment',
    this.rate,
  });

  final String businessDate;

  /// Minor units of [currency].
  final int amount;
  final String currency;

  /// The time of day, when the ledger records one (ISO, UTC).
  final DateTime? occurredAt;
  final String name;
  final String phone;
  final String? contactId;
  final String? channelId;
  final String status;
  final String note;
  final Map<String, String> fields;

  /// `payment` (payments ledger), `debt` or `repayment` (debts ledger).
  final String entryKind;

  /// Books units per one unit of a foreign [currency], as typed; `null` in the business currency.
  final String? rate;
}

/// The fields of an entry the vendor changed. `null` = unchanged.
class EntryChanges {
  const EntryChanges({
    this.businessDate,
    this.amount,
    this.currency,
    this.name,
    this.phone,
    this.contactId,
    this.clearContact = false,
    this.channelId,
    this.clearChannel = false,
    this.note,
    this.fields,
  });

  final String? businessDate;
  final int? amount;
  final String? currency;
  final String? name;
  final String? phone;
  final String? contactId;
  final bool clearContact;
  final String? channelId;
  final bool clearChannel;
  final String? note;

  /// Extra-column keys that changed → new text (`''` clears).
  final Map<String, String>? fields;

  bool get isEmpty =>
      businessDate == null &&
      amount == null &&
      currency == null &&
      name == null &&
      phone == null &&
      contactId == null &&
      !clearContact &&
      channelId == null &&
      !clearChannel &&
      note == null &&
      (fields == null || fields!.isEmpty);
}
