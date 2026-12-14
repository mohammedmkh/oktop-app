/// One recorded entry as the list shows it. Money is in minor units of [currency].
class EntryItem {
  const EntryItem({
    required this.id,
    required this.businessDate,
    required this.name,
    required this.phone,
    required this.amount,
    required this.currency,
    required this.exponent,
    required this.status,
    required this.entryKind,
    required this.isDuplicateSuspected,
    this.note = '',
    this.recordedAt = '',
    this.source = 'manual',
    this.contactId,
    this.contactRemoved = false,
    this.refused = false,
  });

  final String id;

  /// The person the entry is about was deleted: what they took is hidden, only a report's totals count it.
  final bool contactRemoved;

  /// The server refused it: shown with a mark, counted nowhere.
  final bool refused;

  /// The customer or trader the entry is about (a debt, a repayment); `null` for cash income and expenses.
  final String? contactId;

  /// `manual` or `capture` (read from a photographed page).
  final String source;

  /// `YYYY-MM-DD`
  final String businessDate;

  /// The customer or payer; empty when none was written.
  final String name;
  final String phone;
  final int amount;
  final String currency;

  /// Decimals of [currency] (2 for ILS, 3 for JOD), to show the amount.
  final int exponent;

  /// `unverified`, `confirmed` or `debt` (voided entries are not listed).
  final String status;

  /// `payment` (cash income), `expense`, `debt` or `repayment`.
  final String entryKind;
  final bool isDuplicateSuspected;

  /// What the vendor wrote beside the amount.
  final String note;

  /// When it was recorded (ISO), to show the time of day.
  final String recordedAt;
}

/// What the list shows: a search text over name and phone, and an inclusive range of days.
class EntryQuery {
  const EntryQuery(
      {this.search = '',
      this.from,
      this.to,
      this.contactId,
      this.kinds,
      this.captureId,
      this.includeRemoved = false,
      this.limit = 50});

  /// How many entries one online page holds.
  static const onlinePageSize = 50;

  final String search;

  /// `YYYY-MM-DD`, inclusive; `null` = no bound.
  final String? from;
  final String? to;

  /// Only this customer's (or contact's) entries.
  final String? contactId;

  /// Only these kinds of entry (`payment`, `expense`, `debt`, `repayment`); `null` = all.
  final Set<String>? kinds;

  /// Only the entries a photographed page made.
  final String? captureId;

  /// Also what deleted people took (a report's totals).
  final bool includeRemoved;

  /// How many entries to read; the list asks for more as it scrolls.
  final int limit;

  EntryQuery copyWith(
          {String? search,
          String? from,
          String? to,
          bool clearRange = false,
          Set<String>? kinds,
          bool clearKinds = false,
          String? captureId,
          int? limit}) =>
      EntryQuery(
        search: search ?? this.search,
        from: clearRange ? null : (from ?? this.from),
        to: clearRange ? null : (to ?? this.to),
        contactId: contactId,
        kinds: clearKinds ? null : (kinds ?? this.kinds),
        captureId: captureId ?? this.captureId,
        includeRemoved: includeRemoved,
        limit: limit ?? this.limit,
      );
}

/// A whole entry, for its details and for editing.
class EntryRecord {
  const EntryRecord({
    required this.id,
    required this.businessDate,
    required this.occurredAt,
    required this.contactId,
    required this.name,
    required this.phone,
    required this.amount,
    required this.currency,
    required this.channelId,
    required this.status,
    required this.note,
    required this.fields,
    required this.entryKind,
    required this.source,
    required this.duplicateState,
    required this.duplicateOf,
  });

  final String id;
  final String businessDate;

  /// When the vendor says it happened (a time of day), if the ledger records one.
  final String? occurredAt;
  final String? contactId;
  final String name;
  final String phone;
  final int amount;
  final String currency;
  final String? channelId;
  final String status;
  final String note;

  /// Values of the ledger's extra text columns by column key.
  final Map<String, String> fields;
  final String entryKind;

  /// `manual` or `capture`.
  final String source;

  /// `none`, `suspected`, ...
  final String duplicateState;
  final String? duplicateOf;
}

/// A page of entries read from the server (not kept on the phone).
class OnlineEntries {
  const OnlineEntries({required this.items, required this.total});

  final List<EntryItem> items;

  /// How many entries match in all.
  final int total;
}
