import 'package:oktop_app/features/capture/domain/entities/review_row.dart';

/// A contact the phone already has, to reuse instead of creating a second one.
class KnownContact {
  const KnownContact({required this.id, required this.name, this.phone});

  final String id;
  final String name;
  final String? phone;
}

/// What saving a page sends: the push items, in the order the server applies them anyway
/// (contacts, then transactions, then the page's commit). Pure: nothing is written here.
/// See `mobile-sync-protocol.md`, section 4 (`transaction`, `contact`, `capture.commit`).
class CommitPlan {
  const CommitPlan({
    required this.contacts,
    required this.transactions,
    required this.commit,
  });

  /// `contact` payloads for customers that do not exist yet.
  final List<Map<String, dynamic>> contacts;

  /// `transaction` payloads, one per saved line.
  final List<Map<String, dynamic>> transactions;

  /// The `capture.commit` payload: every line of the page, saved ones with their transaction, the others `null`.
  final Map<String, dynamic> commit;

  /// [debts]: a debts ledger, where every line is a customer's debt (the customer is required and there is no
  /// channel). [defaultCurrency] is the business currency, used for lines that were not saved.
  static CommitPlan build({
    required String captureId,
    required List<ReviewRow> rows,
    required bool debts,
    required String defaultCurrency,
    required List<KnownContact> knownContacts,
    required DateTime now,
    required String Function() newId,
  }) {
    final nowIso = now.toUtc().toIso8601String();
    final contacts = <Map<String, dynamic>>[];
    final created =
        <String, String>{}; // matching key → contact id made in this plan
    final transactions = <Map<String, dynamic>>[];
    final commitRows = <Map<String, dynamic>>[];

    String? contactFor(ReviewRow r) {
      if (r.contactId != null) return r.contactId;
      if (!debts) return null;
      final phoneKey = _digits(r.phone);
      final nameKey = r.name.trim().toLowerCase();
      for (final c in knownContacts) {
        if ((phoneKey.isNotEmpty && _digits(c.phone ?? '') == phoneKey) ||
            c.name.trim().toLowerCase() == nameKey) {
          return c.id;
        }
      }
      final key = phoneKey.isNotEmpty ? 'p$phoneKey' : 'n$nameKey';
      return created.putIfAbsent(key, () {
        final id = newId();
        contacts.add({
          'id': id,
          'name': r.name.trim(),
          'phone': r.phone.trim().isEmpty ? null : r.phone.trim(),
          'notes': null,
        });
        return id;
      });
    }

    for (final r in rows) {
      if (!r.selected || !r.canSave(debts: debts)) {
        commitRows.add({
          'rowIndex': r.rowIndex,
          'transactionId': null,
          'final': {
            'currency': r.currency.isEmpty ? defaultCurrency : r.currency
          },
        });
        continue;
      }
      final id = newId();
      final name = r.name.trim().isEmpty ? null : r.name.trim();
      final phone = r.phone.trim().isEmpty ? null : r.phone.trim();
      transactions.add({
        'id': id,
        'businessDate': r.businessDate,
        'recordedAt': nowIso,
        'amount': r.amount,
        'currency': r.currency,
        if (!debts) 'channelId': r.channelId,
        'contactId': contactFor(r),
        'counterpartyName': name,
        'counterpartyPhone': phone,
        // the server sets a debts entry's status itself
        'status': debts ? 'confirmed' : r.status,
        'note': r.note.trim().isEmpty ? null : r.note.trim(),
        if (debts) 'entryKind': 'debt',
        'captureId': captureId,
        'captureRowIndex': r.rowIndex,
      });
      commitRows.add({
        'rowIndex': r.rowIndex,
        'transactionId': id,
        'final': {
          'name': name,
          'amount': r.amount,
          'currency': r.currency,
          if (!debts) 'channelId': r.channelId,
          'phone': phone,
        },
      });
    }

    return CommitPlan(
      contacts: contacts,
      transactions: transactions,
      commit: {
        'captureId': captureId,
        'occurredAt': nowIso,
        'rows': commitRows,
      },
    );
  }

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');
}
