import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';

/// The push items for what the vendor does to an entry (`mobile-sync-protocol.md`, section 4). Pure: nothing is
/// written here; the repository writes the phone's tables and the queue from these.
abstract class EntryPayloads {
  /// A new entry. [debts]: the entry is a debt or a repayment, so the customer is required: an existing one is reused (picked, or matching the typed
  /// name or phone) and otherwise a `contact` item is made first.
  static ({Map<String, dynamic>? contact, Map<String, dynamic> transaction})
      create(
    NewEntry e, {
    required bool debts,
    required List<KnownContact> knownContacts,
    required DateTime now,
    required String Function() newId,
  }) {
    final name = e.name.trim().isEmpty ? null : e.name.trim();
    final phone = e.phone.trim().isEmpty ? null : e.phone.trim();

    Map<String, dynamic>? contact;
    var contactId = e.contactId;
    if (debts && contactId == null) {
      contactId =
          ContactMatcher.find(knownContacts, name: e.name, phone: e.phone)?.id;
      if (contactId == null) {
        contactId = newId();
        contact = {
          'id': contactId,
          'name': name,
          'phone': phone,
          'notes': null
        };
      }
    }
    final extras = {
      for (final f in e.fields.entries)
        if (f.value.trim().isNotEmpty) f.key: f.value.trim(),
    };
    return (
      contact: contact,
      transaction: {
        'id': newId(),
        'businessDate': e.businessDate,
        'recordedAt': now.toUtc().toIso8601String(),
        if (e.occurredAt != null)
          'occurredAt': e.occurredAt!.toUtc().toIso8601String(),
        'amount': e.amount,
        'currency': e.currency,
        if (e.rate != null) 'rate': e.rate,
        if (!debts && e.entryKind != 'expense') 'channelId': e.channelId,
        'contactId': contactId,
        'counterpartyName': name,
        'counterpartyPhone': phone,
        // a debt, a repayment and an expense are not something to verify
        'status': debts || e.entryKind == 'expense' ? 'confirmed' : e.status,
        'note': e.note.trim().isEmpty ? null : e.note.trim(),
        if (extras.isNotEmpty) 'fields': extras,
        if (e.entryKind != 'payment') 'entryKind': e.entryKind,
      },
    );
  }

  /// `transaction.edit`: only the changed fields travel; a changed extra column names only its own key.
  static Map<String, dynamic> edit({
    required String transactionId,
    required EntryChanges changes,
    required DateTime now,
    required String Function() newId,
  }) {
    String? orNull(String? s) =>
        s == null ? null : (s.trim().isEmpty ? null : s.trim());
    return {
      'eventId': newId(),
      'transactionId': transactionId,
      'occurredAt': now.toUtc().toIso8601String(),
      'changes': {
        if (changes.businessDate != null) 'businessDate': changes.businessDate,
        if (changes.amount != null) 'amount': changes.amount,
        if (changes.currency != null) 'currency': changes.currency,
        if (changes.name != null) 'counterpartyName': orNull(changes.name),
        if (changes.phone != null) 'counterpartyPhone': orNull(changes.phone),
        if (changes.contactId != null || changes.clearContact)
          'contactId': changes.contactId,
        if (changes.channelId != null || changes.clearChannel)
          'channelId': changes.channelId,
        if (changes.note != null) 'note': orNull(changes.note),
        if (changes.fields != null && changes.fields!.isNotEmpty)
          'fields': {
            for (final f in changes.fields!.entries)
              f.key: f.value.trim().isEmpty ? null : f.value.trim(),
          },
      },
    };
  }

  /// `transaction.status`: `unverified`, `confirmed`, `debt` or `void`.
  static Map<String, dynamic> status({
    required String transactionId,
    required String status,
    required DateTime now,
    required String Function() newId,
  }) =>
      {
        'eventId': newId(),
        'transactionId': transactionId,
        'occurredAt': now.toUtc().toIso8601String(),
        'status': status,
      };

  /// `transaction.duplicate`: [action] is `keep`, `discard` or `merge` (with [keepId] for a merge).
  static Map<String, dynamic> duplicate({
    required String transactionId,
    required String action,
    String? keepId,
    required DateTime now,
    required String Function() newId,
  }) =>
      {
        'eventId': newId(),
        'transactionId': transactionId,
        'occurredAt': now.toUtc().toIso8601String(),
        'action': action,
        if (keepId != null) 'keepId': keepId,
      };
}
