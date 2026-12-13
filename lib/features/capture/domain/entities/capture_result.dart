// The reading of a page, as the server returns it (backend/contracts/capture-result.schema.json).

/// One thing read from a cell, with how sure the reading is.
class FieldReading<T> {
  const FieldReading({
    required this.raw,
    required this.confidence,
    required this.isUncertain,
    required this.missing,
    required this.value,
  });

  /// What was written, as read.
  final String? raw;
  final double confidence;

  /// The reading is doubtful: the vendor should look at it.
  final bool isUncertain;

  /// Nothing was written in this cell.
  final bool missing;

  /// The reading in usable form (a number in minor units, a channel id, a status).
  final T? value;
}

enum ResultRowState {
  fresh,
  alreadyRecorded,
  possibleDuplicate,
  crossedOut;

  static ResultRowState parse(String value) => switch (value) {
        'already_recorded' => alreadyRecorded,
        'possible_duplicate' => possibleDuplicate,
        'crossed_out' => crossedOut,
        _ => fresh,
      };
}

class ResultRow {
  const ResultRow({
    required this.rowIndex,
    required this.state,
    required this.matchedTransactionId,
    required this.selected,
    required this.name,
    required this.contactId,
    this.candidates = const [],
    required this.phone,
    required this.amount,
    required this.currency,
    required this.channel,
    required this.status,
    required this.note,
    required this.rowConfidence,
    required this.isUncertain,
    this.kind = const FieldReading<String>(
        raw: null,
        confidence: 0,
        isUncertain: false,
        missing: true,
        value: 'payment'),
  });

  final int rowIndex;
  final ResultRowState state;

  /// The entry this line was recognised as (`already_recorded`).
  final String? matchedTransactionId;

  /// The server's suggestion whether to save this line.
  final bool selected;
  final FieldReading<String> name;

  /// The customer or contact the name was matched to.
  final String? contactId;

  /// The customers the line could be, when the server is not sure of one.
  final List<String> candidates;
  final FieldReading<String> phone;

  /// The amount in minor units of [currency].
  final FieldReading<int> amount;
  final String currency;

  /// `value` is the id of one of the vendor's channels.
  final FieldReading<String> channel;

  /// `confirmed`, `debt` or `unverified`.
  final FieldReading<String> status;
  final FieldReading<String> note;

  /// What the line is: `payment` (cash income, the default), `expense`, `debt` or `repayment`. The keyword written on the
  /// line decides; a page read before this existed has none (= `payment`).
  final FieldReading<String> kind;
  final double rowConfidence;
  final bool isUncertain;
}

enum PageKind {
  fresh,
  continuation,
  repeat,
  possibleWrongDate;

  static PageKind parse(String value) => switch (value) {
        'continuation' => continuation,
        'repeat' => repeat,
        'possible_wrong_date' => possibleWrongDate,
        _ => fresh,
      };
}

class PageInfo {
  const PageInfo({
    required this.kind,
    required this.suggestedDate,
    required this.writtenDates,
  });

  final PageKind kind;

  /// The date the page probably belongs to, when it differs from the chosen one (`possible_wrong_date`).
  final String? suggestedDate;

  /// Dates written on the page that differ from the chosen day (`written_date_mismatch` warnings).
  final List<String> writtenDates;
}

class CaptureResult {
  const CaptureResult({
    required this.captureId,
    required this.businessDate,
    required this.page,
    required this.rows,
  });

  final String captureId;
  final String businessDate;
  final PageInfo page;
  final List<ResultRow> rows;
}
