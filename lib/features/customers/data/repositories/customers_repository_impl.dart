import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class CustomersRepositoryImpl extends CustomersRepository {
  CustomersRepositoryImpl({required this.db, required this.state});

  final AppDatabase db;
  final SyncStateStore state;

  /// Re-reads when a contact changes, when something is waiting to be sent (it changes a balance) or when the
  /// currencies change.
  Stream<void> get _changes => db
      .customSelect('select 1',
          readsFrom: {db.contacts, db.outbox, db.syncState}).watch();

  @override
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false}) {
    final q = search.trim();
    return _changes.asyncMap((_) async {
      final rows = await (db.select(db.contacts)
            ..where((t) => q.isEmpty
                ? const Constant(true)
                : (t.name.like('%$q%') | t.phone.like('%$q%')))
            // the last entry first; customers with none come last
            ..orderBy([
              (t) => OrderingTerm(
                  expression: t.lastEntryAt,
                  mode: OrderingMode.desc,
                  nulls: NullsOrder.last),
              (t) => OrderingTerm.asc(t.name),
            ]))
          .get();
      final ctx = await _context();
      final all = [for (final r in rows) _item(r, ctx)];
      return onlyOwing
          ? [
              for (final c in all)
                if (c.standing == CustomerStanding.owes) c
            ]
          : all;
    });
  }

  @override
  Stream<CustomerItem?> watchCustomer(String id) => _changes.asyncMap((_) async {
        final r = await (db.select(db.contacts)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
        return r == null ? null : _item(r, await _context());
      });

  /// The default currency, the decimals of every currency and what is waiting to be sent per customer.
  Future<_Context> _context() async {
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    final def = tenant is Map ? tenant['currency'] as String? ?? '' : '';
    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    final exponents = <String, int>{
      if (currencies is List)
        for (final c in currencies.cast<Map<String, dynamic>>())
          c['code'] as String: (c['exponent'] as num).toInt(),
    };
    final pending = <String, Map<String, int>>{};
    final rows = await (db.select(db.outbox)
          ..where(
              (t) => t.kind.equals('transaction') & t.state.equals('pending')))
        .get();
    for (final row in rows) {
      final p = row.payload;
      final contact = p['contactId'] as String?;
      final kind = p['entryKind'] as String?;
      final currency = p['currency'] as String?;
      final amount = (p['amount'] as num?)?.toInt();
      if (contact == null || currency == null || amount == null) continue;
      if (kind != 'debt' && kind != 'repayment') continue;
      final byCurrency = pending.putIfAbsent(contact, () => {});
      byCurrency[currency] =
          (byCurrency[currency] ?? 0) + (kind == 'debt' ? amount : -amount);
    }
    return _Context(def, exponents, pending);
  }

  CustomerItem _item(ContactRow r, _Context ctx) {
    final sums = <String, int>{...r.balances};
    for (final e in (ctx.pending[r.id] ?? const <String, int>{}).entries) {
      sums[e.key] = (sums[e.key] ?? 0) + e.value;
    }
    final codes = sums.keys.where((c) => sums[c] != 0).toList()
      ..sort((a, b) {
        if (a == ctx.defaultCurrency) return -1;
        if (b == ctx.defaultCurrency) return 1;
        return a.compareTo(b);
      });
    return CustomerItem(
      id: r.id,
      name: r.name,
      phone: r.phone ?? '',
      balances: [
        for (final c in codes)
          CurrencyAmount(
              currency: c, exponent: ctx.exponents[c] ?? 2, amount: sums[c]!),
      ],
      lastEntryAt: r.lastEntryAt,
    );
  }
}

class _Context {
  const _Context(this.defaultCurrency, this.exponents, this.pending);

  final String defaultCurrency;
  final Map<String, int> exponents;

  /// Per customer id, per currency: debts minus repayments recorded on the phone and not sent yet.
  final Map<String, Map<String, int>> pending;
}
