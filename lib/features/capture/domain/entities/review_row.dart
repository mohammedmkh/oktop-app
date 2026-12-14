import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';

/// The longest note (a longer one read from a page is cut, the field shows a counter).
const maxNoteText = 500;

/// The cells of a row the vendor sees and can correct.
enum ReviewField { name, phone, amount, channel, status, note, kind }

/// One line of the page while the vendor reviews it: what was read, with the vendor's corrections.
class ReviewRow {
  const ReviewRow({
    required this.rowIndex,
    required this.state,
    required this.matchedTransactionId,
    required this.selected,
    required this.name,
    required this.contactId,
    required this.phone,
    required this.amount,
    required this.currency,
    required this.channelId,
    required this.status,
    required this.note,
    required this.businessDate,
    required this.doubtful,
    this.written = '',
    this.candidates = const [],
    this.kind = 'payment',
    this.confirmed = false,
    this.picks = 0,
  });

  /// [known] are the phone's customers: the server's link is kept only for one of them whose name or number the line
  /// carries. Any other is just a customer to pick from.
  factory ReviewRow.fromResult(ResultRow r,
      {required String pageDate, required List<KnownContact> known}) {
    final linked = _linked(r, known);
    return ReviewRow(
      rowIndex: r.rowIndex,
      state: r.state,
      matchedTransactionId: r.matchedTransactionId,
      selected: r.selected,
      name: r.name.value ?? r.name.raw ?? '',
      contactId: linked,
      written: (r.name.raw ?? '').trim(),
      candidates: [
        if (linked == null && r.contactId != null) r.contactId!,
        ...r.candidates,
      ],
      // the app asks for no phone and no channel here: a phone written on the page goes to the note
      phone: '',
      amount: r.amount.value,
      currency: r.currency,
      channelId: null,
      // what the vendor confirms on the card is saved as confirmed: the app has no other status
      status: 'confirmed',
      note: _noteWithPhone(
          r.note.value ?? r.note.raw ?? '', r.phone.value ?? r.phone.raw ?? ''),
      businessDate: pageDate,
      // a page is read as a debts page for now: each line is a debt unless it says it was paid back
      kind: r.kind.value == 'repayment' ? 'repayment' : 'debt',
      // nothing is confirmed by itself (Z231): every line waits for the vendor's tap
      doubtful: {
        if (r.kind.isUncertain) ReviewField.kind,
        if (r.name.isUncertain) ReviewField.name,
        if (r.amount.isUncertain || r.amount.value == null) ReviewField.amount,
        if (r.note.isUncertain) ReviewField.note,
      },
    );
  }

  static String? _linked(ResultRow r, List<KnownContact> known) {
    for (final c in known) {
      if (c.id != r.contactId) continue;
      final samePhone = r.phone.value != null && r.phone.value == c.phone;
      return samePhone ||
              foldArabic(r.name.value ?? r.name.raw ?? '') == foldArabic(c.name)
          ? c.id
          : null;
    }
    return null;
  }

  static String _noteWithPhone(String note, String phone) {
    // digits as the amounts are shown: the app's font draws the Eastern ones badly in a sum
    String western(String s) => s.replaceAllMapped(
        RegExp('[٠-٩۰-۹]'), (m) => '${m[0]!.codeUnitAt(0) & 0xF}');
    final n = western(note.trim());
    final p = western(phone.trim());
    final all = p.isEmpty || n.contains(p) ? n : (n.isEmpty ? p : '$n - $p');
    return all.length > maxNoteText ? all.substring(0, maxNoteText) : all;
  }

  final int rowIndex;
  final ResultRowState state;
  final String? matchedTransactionId;

  /// Will this line be saved?
  final bool selected;
  final String name;

  /// The name as it is written on the page.
  final String written;

  /// The customers it could be, when none is sure: the vendor picks.
  final List<String> candidates;

  /// The existing customer or contact the name was matched to.
  final String? contactId;
  final String phone;

  /// In minor units of [currency]; `null` while no usable amount.
  final int? amount;
  final String currency;
  final String? channelId;

  /// `confirmed`, `debt` or `unverified`.
  final String status;
  final String note;

  /// The day this line belongs to (`YYYY-MM-DD`): the page's, unless the vendor moves it.
  final String businessDate;

  /// What this line is: `payment` (cash income), `expense`, `debt` or `repayment`. The vendor can change it.
  final String kind;

  /// The vendor tapped confirm on this card (no line is saved before that).
  final bool confirmed;

  /// How many times a customer was picked for this line: the name field is filled again only then.
  final int picks;

  /// Cells the reading was unsure about and the vendor has not touched yet.
  final Set<ReviewField> doubtful;

  /// A debt or a repayment belongs to a customer.
  bool get needsCustomer => kind == 'debt' || kind == 'repayment';

  /// The server saw this line is already in the ledger, or it is crossed out in the notebook: shown faded, off.
  bool get isFaded =>
      state == ResultRowState.alreadyRecorded ||
      state == ResultRowState.crossedOut;

  /// Can this line be saved? An amount is always needed; a debt or a repayment (and any line of the old debts
  /// notebook, [debts]) also needs the customer.
  bool canSave({required bool debts}) =>
      amount != null &&
      amount! > 0 &&
      currency.isNotEmpty &&
      (!(debts || needsCustomer) || name.trim().isNotEmpty);

  /// On, ready to save and waiting only for the vendor's confirmation.
  bool awaitsConfirmation({required bool debts}) =>
      selected && canSave(debts: debts) && !confirmed;

  /// A change made by the vendor: that cell is no longer in doubt.
  ReviewRow edit({
    bool? selected,
    String? name,
    String? phone,
    int? amount,
    bool clearAmount = false,
    String? channelId,
    bool clearChannel = false,
    String? status,
    String? note,
    String? businessDate,
    String? kind,
    bool? confirmed,
    String? contactId,
  }) =>
      ReviewRow(
        rowIndex: rowIndex,
        state: state,
        matchedTransactionId: matchedTransactionId,
        selected: selected ?? this.selected,
        name: name ?? this.name,
        // a different name is no longer the matched contact, unless one is being picked now
        contactId: contactId ??
            (name != null && name != this.name ? null : this.contactId),
        phone: phone ?? this.phone,
        amount: clearAmount ? null : (amount ?? this.amount),
        currency: currency,
        channelId: clearChannel ? null : (channelId ?? this.channelId),
        written: written,
        candidates: candidates,
        picks: contactId == null ? picks : picks + 1,
        status: status ?? this.status,
        note: note ?? this.note,
        businessDate: businessDate ?? this.businessDate,
        kind: kind ?? this.kind,
        // moving a line to another destination asks for the confirmation again
        confirmed: confirmed ??
            (kind != null && kind != this.kind ? false : this.confirmed),
        doubtful: {
          if (kind == null && doubtful.contains(ReviewField.kind))
            ReviewField.kind,
          for (final f in doubtful)
            if (!((f == ReviewField.name && name != null) ||
                (f == ReviewField.phone && phone != null) ||
                (f == ReviewField.amount && (amount != null || clearAmount)) ||
                (f == ReviewField.channel &&
                    (channelId != null || clearChannel)) ||
                (f == ReviewField.status && status != null) ||
                (f == ReviewField.note && note != null)))
              if (f != ReviewField.kind) f,
        },
      );
}
