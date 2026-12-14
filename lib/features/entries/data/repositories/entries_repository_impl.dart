import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/currencies/domain/repositories/currencies_repository.dart';
import 'package:oktop_app/features/entries/domain/entities/channel_setting.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/domain/logic/entry_payloads.dart';
import 'package:oktop_app/features/entries/domain/logic/note_suggester.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';
import 'package:uuid/uuid.dart';

class EntriesRepositoryImpl extends EntriesRepository {
  EntriesRepositoryImpl({
    required this.db,
    required this.outbox,
    required this.state,
    required this.currenciesRepository,
    required this.api,
    required this.limit,
    required this.networkInfo,
    DateTime Function()? clock,
    String Function()? newId,
  })  : _clock = clock ?? DateTime.now,
        _newId = newId ?? (() => const Uuid().v7());

  final AppDatabase db;
  final OutboxStore outbox;
  final SyncStateStore state;
  final CurrenciesRepository currenciesRepository;
  final EntriesLimit limit;
  final ApiConsumer api;
  final NetworkInfo networkInfo;
  final DateTime Function() _clock;
  final String Function() _newId;

  // ---- reading ----------------------------------------------------------------------------------------------------

  @override
  Stream<List<EntryItem>> watchEntries(EntryQuery query) {
    final select = db.select(db.transactions)
      ..where((t) {
        Expression<bool> cond = t.status.equals('void').not();
        if (query.from != null) {
          cond = cond & t.businessDate.isBiggerOrEqualValue(query.from!);
        }
        if (query.to != null) {
          cond = cond & t.businessDate.isSmallerOrEqualValue(query.to!);
        }
        if (query.contactId != null) {
          cond = cond & t.contactId.equals(query.contactId!);
        }
        if (query.kinds != null) {
          cond = cond & t.entryKind.isIn(query.kinds!);
        }
        if (query.captureId != null) {
          cond = cond & t.captureId.equals(query.captureId!);
        }
        return cond;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.businessDate),
        (t) => OrderingTerm.desc(t.recordedAt),
      ]);
    // a search reads every row and keeps the matches: SQL cannot spell Arabic loosely
    final search = query.search.trim();
    if (search.isEmpty) select.limit(query.limit);
    // read again when a person changes too: deleting one (or undoing it) changes how his entries are named
    return db
        .customSelect('select 1',
            readsFrom: {db.transactions, db.contacts, db.outbox})
        .watch()
        .asyncMap((_) async {
          var rows = await select.get();
          final exponents = await _exponents();
          final names = await _contactNames();
          final refused = await UnreflectedEntries(db).refusedIds();
          // what a deleted person took is closed with him (Z236): only the totals of a report still count it
          if (!query.includeRemoved) {
            rows = [
              for (final r in rows)
                if (r.entryKind != 'debt' ||
                    r.contactId == null ||
                    names.containsKey(r.contactId))
                  r
            ];
          }
          if (search.isNotEmpty) {
            rows = rows
                .where((r) => matchesSearch(search,
                    name: r.counterpartyName ?? names[r.contactId] ?? '',
                    phone: r.counterpartyPhone ?? ''))
                .take(query.limit)
                .toList();
          }
          return [
            for (final r in rows)
              EntryItem(
                id: r.id,
                businessDate: r.businessDate,
                name: r.counterpartyName ?? names[r.contactId] ?? '',
                phone: r.counterpartyPhone ?? '',
                amount: r.amount,
                currency: r.currency,
                exponent: exponents[r.currency] ?? 2,
                status: r.status,
                entryKind: r.entryKind,
                isDuplicateSuspected: r.duplicateState == 'suspected',
                note: r.note ?? '',
                recordedAt: r.recordedAt,
                source: r.source,
                contactId: r.contactId,
                contactRemoved:
                    r.contactId != null && !names.containsKey(r.contactId),
                refused: refused.contains(r.id),
              ),
          ];
        });
  }

  Future<Map<String, String>> _contactNames() async => {
        for (final c in await db.select(db.contacts).get()) c.id: c.name,
      };

  Future<Map<String, int>> _exponents() async {
    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    return {
      if (currencies is List)
        for (final c in currencies.cast<Map<String, dynamic>>())
          c['code'] as String: (c['exponent'] as num).toInt(),
    };
  }

  @override
  Future<Either<Failure, OnlineEntries>> fetchOnline(EntryQuery query,
      {int page = 1}) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      final q = query.search.trim();
      final answer = await api.get(EndPoints.transactions, queryParameters: {
        'page': page,
        'pageSize': EntryQuery.onlinePageSize,
        'sort': '-businessDate',
        if (q.isNotEmpty) 'q': q,
        if (query.from != null) 'filter[businessDate][gte]': query.from,
        if (query.to != null) 'filter[businessDate][lte]': query.to,
        if (query.contactId != null) 'filter[contactId]': query.contactId,
        if (query.captureId != null) 'filter[captureId]': query.captureId,
        // voided entries are left out, as on the phone
        'filter[status][in]': 'unverified,confirmed,debt',
        if (query.kinds != null && query.kinds!.isNotEmpty)
          'filter[entryKind][in]': query.kinds!.join(','),
      }) as Map;
      final exponents = await _exponents();
      return Right(OnlineEntries(
        items: [
          for (final r in (answer['data'] as List).cast<Map<String, dynamic>>())
            EntryItem(
              id: r['id'] as String,
              businessDate: r['businessDate'] as String,
              name: r['counterpartyName'] as String? ?? '',
              phone: r['counterpartyPhone'] as String? ?? '',
              amount: (r['amount'] as num).toInt(),
              currency: r['currency'] as String,
              exponent: exponents[r['currency']] ?? 2,
              status: r['status'] as String,
              entryKind: r['entryKind'] as String? ?? 'payment',
              isDuplicateSuspected: r['duplicateState'] == 'suspected',
              note: r['note'] as String? ?? '',
              source: r['source'] as String? ?? 'manual',
              contactId: r['contactId'] as String?,
              recordedAt: r['recordedAt'] as String? ?? '',
            ),
        ],
        total: ((answer['meta'] as Map?)?['total'] as num?)?.toInt() ?? 0,
      ));
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<int> localWindowDays() => state.localWindowDays;

  @override
  Stream<EntryRecord?> watchEntry(String id) =>
      (db.select(db.transactions)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .asyncMap((r) async {
        if (r == null) return null;
        final names = await _contactNames();
        return EntryRecord(
          id: r.id,
          businessDate: r.businessDate,
          occurredAt: r.occurredAt,
          contactId: r.contactId,
          name: r.counterpartyName ?? names[r.contactId] ?? '',
          phone: r.counterpartyPhone ?? '',
          amount: r.amount,
          currency: r.currency,
          channelId: r.channelId,
          status: r.status,
          note: r.note ?? '',
          fields: {for (final e in r.fields.entries) e.key: e.value.toString()},
          entryKind: r.entryKind,
          source: r.source,
          duplicateState: r.duplicateState,
          duplicateOf: r.duplicateOf,
        );
      });

  @override
  Future<EntryFormContext> formContext() async {
    final ledger = await (db.select(db.ledgers)..limit(1)).getSingleOrNull();
    final columns = await (db.select(db.ledgerColumns)
          ..where((t) => t.hidden.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final mine = await currenciesRepository.read();
    return EntryFormContext(
      debts: ledger?.type == 'debts',
      showTime: ledger?.showTime ?? false,
      columns: [
        for (final c in columns)
          FormColumn(
            key: c.key,
            systemKey: c.systemKey,
            label: c.label['ar']?.toString() ?? c.key,
            required: c.required,
          ),
      ],
      channels: [
        for (final c in await _channels())
          if (!c.hidden) ChannelOption(id: c.id, label: c.label),
      ],
      // only the currencies the vendor works in, the default first
      currencies: [
        for (final code in mine.chosen)
          CurrencyOption(
              code: code,
              symbol: mine.symbolOf(code),
              exponent: mine.exponentOf(code)),
      ],
      currency: mine.defaultCode,
      lastRates: {
        for (final e
            in ((await state.readJson(SyncStateStore.ratesKey)) as Map? ??
                    const {})
                .entries)
          '${e.key}': '${e.value}',
      },
    );
  }

  Future<List<ChannelSetting>> _channels() async {
    final prefs = {
      for (final p in await db.select(db.channelPreferences).get())
        p.channelId: p.hidden,
    };
    return [
      for (final c in await (db.select(db.channels)
            ..where((t) => t.enabled.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get())
        ChannelSetting(
          id: c.id,
          label: c.label['ar']?.toString() ?? c.key ?? '',
          isGlobal: c.isGlobal,
          hidden: prefs[c.id] == true,
        ),
    ];
  }

  @override
  Stream<List<ChannelSetting>> watchChannels() =>
      db.select(db.channels).watch().asyncMap((_) => _channels());

  @override
  Future<List<KnownContact>> findContacts(String query) async {
    if (query.trim().isEmpty) return const [];
    return ContactMatcher.similar([
      for (final c in await db.select(db.contacts).get())
        KnownContact(id: c.id, name: c.name, phone: c.phone)
    ], query);
  }

  @override
  Future<List<String>> noteHistory(
      {required bool person, String? contactId}) async {
    final trader = person &&
        contactId != null &&
        (await (db.select(db.contacts)..where((c) => c.id.equals(contactId)))
                    .getSingleOrNull())
                ?.kind ==
            'trader';
    final rows = await db.customSelect(
      'SELECT t.note AS n FROM transactions t LEFT JOIN contacts c ON c.id = t.contact_id '
      "WHERE t.note IS NOT NULL AND TRIM(t.note) <> '' AND t.status <> 'void' "
      "AND (t.entry_kind IN ('debt', 'repayment')) = ? "
      "AND (COALESCE(c.kind, 'customer') = 'trader') = ? "
      'ORDER BY t.recorded_at DESC, t.rowid DESC',
      variables: [Variable.withBool(person), Variable.withBool(trader)],
      readsFrom: {db.transactions, db.contacts},
    ).get();
    return NoteSuggester.rank([for (final r in rows) r.read<String>('n')]);
  }

  // ---- writing (always on the phone first, then queued) -----------------------------------------------------------

  @override
  Future<Either<Failure, void>> addEntry(NewEntry entry) async {
    // the plan's cap on entries: told at once, nothing is recorded
    final limited = await limit.reached();
    if (limited != null) return Left(limited);
    return _addEntry(entry);
  }

  Future<Either<Failure, void>> _addEntry(NewEntry entry) => _write(() async {
        final plan = EntryPayloads.create(
          entry,
          debts: entry.entryKind == 'debt' || entry.entryKind == 'repayment',
          knownContacts: [
            for (final c in await db.select(db.contacts).get())
              KnownContact(id: c.id, name: c.name, phone: c.phone),
          ],
          now: _clock(),
          newId: _newId,
        );
        // the rate typed for a foreign currency is offered again next time
        final rate = entry.rate;
        if (rate != null) {
          final rates = Map<String, dynamic>.from(
              (await state.readJson(SyncStateStore.ratesKey)) as Map? ??
                  const {});
          await state.writeJson(
              SyncStateStore.ratesKey, {...rates, entry.currency: rate});
        }
        // the new customer, if any, is queued before the entry that uses it
        await db.transaction(() async {
          final contact = plan.contact;
          if (contact != null) {
            await outbox.record(
              kind: 'contact',
              payload: contact,
              applyLocal: () => db.into(db.contacts).insertOnConflictUpdate(
                    ContactsCompanion.insert(
                      id: contact['id'] as String,
                      name: contact['name'] as String? ?? '',
                      phone: Value(contact['phone'] as String?),
                    ),
                  ),
            );
          }
          final t = plan.transaction;
          await outbox.record(
            kind: 'transaction',
            payload: t,
            applyLocal: () => db.into(db.transactions).insertOnConflictUpdate(
                  TransactionsCompanion.insert(
                    id: t['id'] as String,
                    businessDate: t['businessDate'] as String,
                    occurredAt: Value(t['occurredAt'] as String?),
                    recordedAt: t['recordedAt'] as String,
                    contactId: Value(t['contactId'] as String?),
                    counterpartyName: Value(t['counterpartyName'] as String?),
                    counterpartyPhone: Value(t['counterpartyPhone'] as String?),
                    amount: t['amount'] as int,
                    currency: t['currency'] as String,
                    channelId: Value(t['channelId'] as String?),
                    status: t['status'] as String,
                    note: Value(t['note'] as String?),
                    fields: Value(Map<String, dynamic>.from(
                        (t['fields'] as Map?) ?? const {})),
                    entryKind: Value(t['entryKind'] as String? ?? 'payment'),
                    source: const Value('manual'),
                  ),
                ),
          );
        });
      });

  @override
  Future<Either<Failure, void>> editEntry(String id, EntryChanges changes) =>
      _write(() async {
        if (changes.isEmpty) return;
        final payload = EntryPayloads.edit(
            transactionId: id, changes: changes, now: _clock(), newId: _newId);
        await outbox.record(
          kind: 'transaction.edit',
          payload: payload,
          applyLocal: () async {
            final row = await (db.select(db.transactions)
                  ..where((t) => t.id.equals(id)))
                .getSingle();
            String? orNull(String? s) =>
                s == null ? null : (s.trim().isEmpty ? null : s.trim());
            final fields = {...row.fields};
            for (final f
                in (changes.fields ?? const <String, String>{}).entries) {
              if (f.value.trim().isEmpty) {
                fields.remove(f.key);
              } else {
                fields[f.key] = f.value.trim();
              }
            }
            await (db.update(db.transactions)..where((t) => t.id.equals(id)))
                .write(
              TransactionsCompanion(
                businessDate: changes.businessDate == null
                    ? const Value.absent()
                    : Value(changes.businessDate!),
                amount: changes.amount == null
                    ? const Value.absent()
                    : Value(changes.amount!),
                currency: changes.currency == null
                    ? const Value.absent()
                    : Value(changes.currency!),
                counterpartyName: changes.name == null
                    ? const Value.absent()
                    : Value(orNull(changes.name)),
                counterpartyPhone: changes.phone == null
                    ? const Value.absent()
                    : Value(orNull(changes.phone)),
                contactId: changes.contactId != null || changes.clearContact
                    ? Value(changes.contactId)
                    : const Value.absent(),
                channelId: changes.channelId != null || changes.clearChannel
                    ? Value(changes.channelId)
                    : const Value.absent(),
                note: changes.note == null
                    ? const Value.absent()
                    : Value(orNull(changes.note)),
                fields: changes.fields == null
                    ? const Value.absent()
                    : Value(fields),
              ),
            );
          },
        );
      });

  @override
  Future<Either<Failure, void>> setStatus(String id, String status) =>
      _write(() async {
        await outbox.record(
          kind: 'transaction.status',
          payload: EntryPayloads.status(
              transactionId: id, status: status, now: _clock(), newId: _newId),
          applyLocal: () => (db.update(db.transactions)
                ..where((t) => t.id.equals(id)))
              .write(TransactionsCompanion(status: Value(status))),
        );
      });

  @override
  Future<Either<Failure, void>> deleteForever(String id) async {
    try {
      final row = await (db.select(db.transactions)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (row == null) return const Right(null);
      if (row.status != 'void') {
        return Left(Failure(code: 'CONFLICT'));
      }
      // what is still waiting to be sent about this entry
      final waiting = await db.customSelect(
        "SELECT kind FROM outbox WHERE state = 'pending' AND payload LIKE ?",
        variables: [Variable.withString('%$id%')],
        readsFrom: {db.outbox},
      ).get();
      final kinds = [for (final r in waiting) r.read<String>('kind')];
      if (kinds.contains('transaction')) {
        // the server never got it: nothing to erase there, drop it and everything queued about it
        await _dropLocal(id, queue: true);
        return const Right(null);
      }
      if (kinds.isNotEmpty) return Left(Failure(code: 'UNSENT_DATA'));
      if (!await networkInfo.isConnected) {
        return Left(Failure(code: 'NETWORK_ERROR'));
      }
      try {
        await api.delete('${EndPoints.transactions}/$id');
      } on ServerException catch (e) {
        // the server has no such entry any more: the phone's copy goes too
        if (e.errorModel.code != 'NOT_FOUND') {
          return Left(e.errorModel.toFailure());
        }
      }
      await _dropLocal(id);
      return const Right(null);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  Future<void> _dropLocal(String id, {bool queue = false}) =>
      db.transaction(() async {
        if (queue) {
          await db.customUpdate(
            'DELETE FROM outbox WHERE payload LIKE ?',
            variables: [Variable.withString('%$id%')],
            updates: {db.outbox},
          );
        }
        await (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();
      });

  @override
  Future<Either<Failure, void>> resolveDuplicate(String id, String action,
          {String? keepId}) =>
      _write(() async {
        final row = await (db.select(db.transactions)
              ..where((t) => t.id.equals(id)))
            .getSingle();
        await outbox.record(
          kind: 'transaction.duplicate',
          payload: EntryPayloads.duplicate(
              transactionId: id,
              action: action,
              keepId: keepId,
              now: _clock(),
              newId: _newId),
          // the phone shows the likely outcome now; the next pull brings the server's exact one
          applyLocal: () async {
            // a merge keeps one of the two (the original unless told otherwise) and voids the other
            final voidThis =
                action == 'discard' || (action == 'merge' && keepId != id);
            await (db.update(db.transactions)..where((t) => t.id.equals(id)))
                .write(
              TransactionsCompanion(
                duplicateState: const Value('dismissed'),
                status: voidThis ? const Value('void') : const Value.absent(),
              ),
            );
            final original = row.duplicateOf;
            if (action == 'merge' && keepId == id && original != null) {
              await (db.update(db.transactions)
                    ..where((t) => t.id.equals(original)))
                  .write(const TransactionsCompanion(status: Value('void')));
            }
          },
        );
      });

  @override
  Future<Either<Failure, void>> setChannelHidden(
          String channelId, bool hidden) =>
      _write(() async {
        await outbox.record(
          kind: 'channel.preference',
          payload: {'channelId': channelId, 'hidden': hidden},
          applyLocal: () =>
              db.into(db.channelPreferences).insertOnConflictUpdate(
                    ChannelPreferencesCompanion.insert(
                        channelId: channelId, hidden: hidden),
                  ),
        );
      });

  Future<Either<Failure, void>> _write(Future<void> Function() action) async {
    try {
      await action();
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }
}
