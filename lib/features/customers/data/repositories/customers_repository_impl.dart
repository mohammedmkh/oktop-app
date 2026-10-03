import 'package:drift/drift.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class CustomersRepositoryImpl extends CustomersRepository {
  CustomersRepositoryImpl({required this.db, required this.state});

  final AppDatabase db;
  final SyncStateStore state;

  @override
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false}) {
    final q = search.trim();
    final select = db.select(db.contacts)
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
      ]);
    return select.watch().asyncMap((rows) async {
      final (currency, exponent) = await _currency();
      final all = [for (final r in rows) _item(r, currency, exponent)];
      return onlyOwing
          ? [
              for (final c in all)
                if (c.balance > 0) c
            ]
          : all;
    });
  }

  @override
  Stream<CustomerItem?> watchCustomer(String id) =>
      (db.select(db.contacts)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .asyncMap((r) async {
        if (r == null) return null;
        final (currency, exponent) = await _currency();
        return _item(r, currency, exponent);
      });

  /// A debts ledger is kept in the business currency, so a customer has one balance, in that currency.
  Future<(String, int)> _currency() async {
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    final currency = tenant is Map ? tenant['currency'] as String? ?? '' : '';
    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    var exponent = 2;
    if (currencies is List) {
      for (final c in currencies.cast<Map<String, dynamic>>()) {
        if (c['code'] == currency) exponent = (c['exponent'] as num).toInt();
      }
    }
    return (currency, exponent);
  }

  CustomerItem _item(ContactRow r, String currency, int exponent) =>
      CustomerItem(
        id: r.id,
        name: r.name,
        phone: r.phone ?? '',
        balance: r.balances[currency] ?? 0,
        currency: currency,
        exponent: exponent,
        lastEntryAt: r.lastEntryAt,
      );
}
