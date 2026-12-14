import 'package:oktop_app/features/customers/domain/entities/deleted_person.dart';
import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';
import 'package:uuid/uuid.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class CustomersRepositoryImpl extends CustomersRepository {
  CustomersRepositoryImpl({
    required this.db,
    required this.state,
    required this.outbox,
    String Function()? newId,
  }) : _newId = newId ?? (() => const Uuid().v7());

  final AppDatabase db;
  final SyncStateStore state;
  final OutboxStore outbox;
  final String Function() _newId;

  /// Re-reads when a contact changes, when something is waiting to be sent (it changes a balance) or when the
  /// currencies change.
  Stream<void> get _changes => db.customSelect('select 1', readsFrom: {
        db.contacts,
        db.outbox,
        db.syncState,
        db.transactions
      }).watch();

  @override
  Stream<List<CustomerItem>> watchCustomers(
      {String search = '', bool onlyOwing = false, String? kind}) {
    final q = search.trim();
    return _changes.asyncMap((_) async {
      final rows = await (db.select(db.contacts)
            ..where((t) =>
                kind == null ? const Constant(true) : t.kind.equals(kind))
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
      final all = [
        for (final r in rows)
          if (matchesSearch(q, name: r.name, phone: r.phone ?? ''))
            _item(r, ctx)
      ];
      return onlyOwing
          ? [
              for (final c in all)
                if (c.standing == CustomerStanding.owes) c
            ]
          : all;
    });
  }

  @override
  Stream<CustomerItem?> watchCustomer(String id) =>
      _changes.asyncMap((_) async {
        final r = await (db.select(db.contacts)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
        return r == null ? null : _item(r, await _context());
      });

  @override
  Future<Either<Failure, String>> addCustomer(
      {required String name,
      String phone = '',
      String kind = 'customer'}) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return Left(Failure(code: 'NAME_REQUIRED'));
    final number = cleanPhone(phone);
    try {
      // the same number is the same person: no second customer
      if (number.isNotEmpty) {
        final key = number.replaceAll('+', '');
        final same = (await db.select(db.contacts).get()).where((c) {
          final other = (c.phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
          return other.isNotEmpty && _sameNumber(other, key);
        });
        if (same.isNotEmpty) return Right(same.first.id);
      }
      final id = _newId();
      await outbox.record(
        kind: 'contact',
        payload: {
          'id': id,
          'kind': kind,
          'name': cleanName,
          'phone': number.isEmpty ? null : number,
          'notes': null,
        },
        applyLocal: () => db.into(db.contacts).insertOnConflictUpdate(
              ContactsCompanion.insert(
                id: id,
                name: cleanName,
                kind: Value(kind),
                phone: Value(number.isEmpty ? null : number),
              ),
            ),
      );
      return Right(id);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> editCustomer(String id,
      {required String name, required String phone}) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return Left(Failure(code: 'NAME_REQUIRED'));
    final number = cleanPhone(phone);
    try {
      final row = await (db.select(db.contacts)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return Left(Failure(code: 'NOT_FOUND'));
      final nameChanged = cleanName != row.name;
      final phoneChanged = number != (row.phone ?? '');
      if (!nameChanged && !phoneChanged) return const Right(null);
      await outbox.record(
        kind: 'contact.update',
        payload: {
          'id': id,
          if (nameChanged) 'name': cleanName,
          if (phoneChanged) 'phone': number.isEmpty ? null : number,
        },
        applyLocal: () =>
            (db.update(db.contacts)..where((t) => t.id.equals(id))).write(
          ContactsCompanion(
            name: Value(cleanName),
            phone: Value(number.isEmpty ? null : number),
          ),
        ),
      );
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<({List<String> sameName, List<String> samePhone})> lookalikes(
      String id,
      {required String name,
      required String phone}) async {
    final n = name.trim();
    final key = cleanPhone(phone).replaceAll(RegExp(r'[^0-9]'), '');
    final others = await (db.select(db.contacts)
          ..where((t) => t.id.equals(id).not()))
        .get();
    return (
      sameName: [
        for (final c in others)
          if (n.isNotEmpty && foldArabic(c.name) == foldArabic(n)) c.name
      ],
      samePhone: [
        for (final c in others)
          if (key.isNotEmpty &&
              _sameNumber(
                  (c.phone ?? '').replaceAll(RegExp(r'[^0-9]'), ''), key))
            c.name
      ],
    );
  }

  @override
  Stream<List<DeletedPerson>> watchDeleted() =>
      _changes.asyncMap((_) async {
        final stored = await state.readJson(SyncStateStore.deletedPartiesKey);
        if (stored is! List) return const <DeletedPerson>[];
        final ctx = await _context();
        // brought back here and not sent yet, or already back on the phone
        final back = <Object?>{
          for (final r in await (db.select(db.outbox)
                ..where((t) =>
                    t.kind.equals('contact.update') &
                    t.state.equals('pending')))
              .get())
            if (r.payload['archived'] == false) r.payload['id'],
          for (final c in await db.select(db.contacts).get()) c.id,
        };
        return [
          for (final m in stored.cast<Map<String, dynamic>>())
            if (!back.contains(m['id']))
              DeletedPerson(
                id: m['id'] as String,
                name: m['name'] as String,
                phone: m['phone'] as String? ?? '',
                isTrader: m['kind'] == 'trader',
                deletedAt:
                    DateTime.parse(m['deletedAt'] as String).toLocal(),
                closed: [
                  for (final c in (m['closed'] as List)
                      .cast<Map<String, dynamic>>())
                    CurrencyAmount(
                        currency: c['currency'] as String,
                        exponent: ctx.exponents[c['currency']] ?? 2,
                        amount: (c['amount'] as num).toInt()),
                ],
              ),
        ];
      });

  /// The people deleted in this session, kept in memory so the undo right after puts back the same row.
  final _deleted = <String, ContactRow>{};

  @override
  Future<Either<Failure, void>> restoreCustomer(String id) async {
    // the undo has the row at hand; one picked from the deleted list comes back with the next sync
    final row = _deleted.remove(id);
    try {
      await outbox.record(
        kind: 'contact.update',
        payload: {'id': id, 'archived': false},
        applyLocal: () async {
          if (row != null) {
            await db
                .into(db.contacts)
                .insertOnConflictUpdate(row.toCompanion(true));
          }
        },
      );
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCustomer(String id) async {
    try {
      final row = await (db.select(db.contacts)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row != null) _deleted[id] = row;
      await outbox.record(
        kind: 'contact.update',
        payload: {'id': id, 'archived': true},
        applyLocal: () async {
          // his entries stay in the records under his name, so the name is written on them before he goes
          if (row != null) {
            await (db.update(db.transactions)
                  ..where((t) =>
                      t.contactId.equals(id) & t.counterpartyName.isNull()))
                .write(
                    TransactionsCompanion(counterpartyName: Value(row.name)));
          }
          await (db.delete(db.contacts)..where((t) => t.id.equals(id))).go();
        },
      );
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  /// `+970598099091` and `0598099091` are the same number: compare the last nine digits.
  static bool _sameNumber(String a, String b) {
    String tail(String v) => v.length > 9 ? v.substring(v.length - 9) : v;
    return a.length >= 7 && b.length >= 7 && tail(a) == tail(b);
  }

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
    void add(EntrySnapshot? e, int sign) {
      final contact = e?.contactId;
      if (e == null || contact == null) return;
      if (e.kind != 'debt' && e.kind != 'repayment') return;
      final byCurrency = pending.putIfAbsent(contact, () => {});
      byCurrency[e.currency] = (byCurrency[e.currency] ?? 0) +
          sign * (e.kind == 'debt' ? e.amount : -e.amount);
    }

    // what the server's balances do not show yet: entries added, edited, cancelled or brought back here
    final unreflected = UnreflectedEntries(db);
    for (final c in await unreflected.changes()) {
      add(c.before, -1);
      add(c.now, 1);
    }
    final refused = await unreflected.refusedIds();
    // what each customer took on credit since the first of this month, and the limit the vendor set (a warning only)
    final settings = await state.readJson(SyncStateStore.settingsKey);
    final rawLimit = settings is Map ? settings['monthlyDebtLimit'] : null;
    final limit = rawLimit is num ? rawLimit.toInt() : 0;
    final monthTaken = <String, int>{};
    if (limit > 0 && def.isNotEmpty) {
      final now = DateTime.now();
      final from = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
      final debts = await (db.select(db.transactions)
            ..where((t) =>
                t.entryKind.equals('debt') &
                t.status.equals('void').not() &
                t.currency.equals(def) &
                t.businessDate.isBiggerOrEqualValue(from) &
                t.contactId.isNotNull()))
          .get();
      for (final d in debts.where((d) => !refused.contains(d.id))) {
        monthTaken[d.contactId!] = (monthTaken[d.contactId!] ?? 0) + d.amount;
      }
    }
    return _Context(def, exponents, pending, limit, monthTaken);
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
      kind: r.kind,
      balances: [
        for (final c in codes)
          CurrencyAmount(
              currency: c, exponent: ctx.exponents[c] ?? 2, amount: sums[c]!),
      ],
      monthTaken: ctx.monthTaken[r.id] ?? 0,
      monthLimit: r.kind == 'customer' ? ctx.limit : 0,
      limitCurrency: ctx.defaultCurrency,
      limitExponent: ctx.exponents[ctx.defaultCurrency] ?? 2,
      // something recorded on the phone and not sent yet is a movement of today, not a debt nobody touched
      lastEntryAt: ctx.pending.containsKey(r.id)
          ? DateTime.now().toUtc().toIso8601String()
          : r.lastEntryAt,
    );
  }
}

class _Context {
  const _Context(this.defaultCurrency, this.exponents, this.pending, this.limit,
      this.monthTaken);

  final String defaultCurrency;
  final Map<String, int> exponents;

  /// Per customer id, per currency: debts minus repayments recorded on the phone and not sent yet.
  final Map<String, Map<String, int>> pending;

  /// The monthly debt limit in minor units of the default currency (0 = none) and what each customer took this month.
  final int limit;
  final Map<String, int> monthTaken;
}
