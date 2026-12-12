import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/domain/logic/entry_payloads.dart';
import 'package:oktop_app/features/entries/domain/logic/note_suggester.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _NoApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('no API in this test');
}

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

void main() {
  final now = DateTime.utc(2026, 10, 3, 9);
  var n = 0;
  String id() => 'id${++n}';
  setUp(() => n = 0);

  group('the push items', () {
    test(
        'a debt in dollars carries the rate typed; one in the business currency none (Z212)',
        () {
      NewEntry debt(String currency, String? rate) => NewEntry(
          businessDate: '2026-12-11',
          amount: 1000,
          currency: currency,
          contactId: 'c1',
          entryKind: 'debt',
          rate: rate);
      Map<String, Object?> sent(NewEntry e) => EntryPayloads.create(e,
              debts: true, knownContacts: const [], now: now, newId: id)
          .transaction;
      expect(sent(debt('USD', '3.65'))['rate'], '3.65');
      expect(sent(debt('ILS', null)).containsKey('rate'), isFalse);
    });

    test(
        'an expense: its kind travels, it is confirmed, no channel, no customer',
        () {
      final p = EntryPayloads.create(
        const NewEntry(
          businessDate: '2026-10-03',
          amount: 1200,
          currency: 'ILS',
          channelId: 'ch1',
          status: 'unverified',
          note: ' كهرباء ',
          entryKind: 'expense',
        ),
        debts: false,
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(p.contact, isNull);
      final t = p.transaction;
      expect(t['entryKind'], 'expense');
      expect(t['status'], 'confirmed');
      expect(t.containsKey('channelId'), isFalse);
      expect(t['note'], 'كهرباء');
      expect(t['contactId'], isNull);
    });

    test(
        'a payment: no entry kind, a channel, the extra columns in fields, blanks are null',
        () {
      final p = EntryPayloads.create(
        const NewEntry(
          businessDate: '2026-10-03',
          amount: 15050,
          currency: 'ILS',
          name: ' أبو أحمد ',
          channelId: 'ch1',
          fields: {'col_a': 'غرفة 3', 'col_b': '  '},
        ),
        debts: false,
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(p.contact, isNull);
      final t = p.transaction;
      expect(t['counterpartyName'], 'أبو أحمد');
      expect(t['counterpartyPhone'], isNull);
      expect(t['channelId'], 'ch1');
      expect(t['fields'], {'col_a': 'غرفة 3'});
      expect(t.containsKey('entryKind'), isFalse);
      expect(t['status'], 'confirmed');
      expect(t.containsKey('occurredAt'), isFalse);
    });

    test(
        'a debt: a new customer is made first; a typed name of an existing one is reused',
        () {
      final fresh = EntryPayloads.create(
        const NewEntry(
            businessDate: '2026-10-03',
            amount: 500,
            currency: 'ILS',
            name: 'سلمى',
            entryKind: 'debt'),
        debts: true,
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(fresh.contact!['name'], 'سلمى');
      expect(fresh.transaction['contactId'], fresh.contact!['id']);
      expect(fresh.transaction['entryKind'], 'debt');
      expect(fresh.transaction['status'], 'confirmed');
      expect(fresh.transaction.containsKey('channelId'), isFalse);

      final reused = EntryPayloads.create(
        const NewEntry(
            businessDate: '2026-10-03',
            amount: 500,
            currency: 'ILS',
            name: 'سلمى',
            entryKind: 'repayment'),
        debts: true,
        knownContacts: const [KnownContact(id: 'known', name: 'سلمى')],
        now: now,
        newId: id,
      );
      expect(reused.contact, isNull);
      expect(reused.transaction['contactId'], 'known');
      expect(reused.transaction['entryKind'], 'repayment');
    });

    test(
        'an edit sends only what changed; a cleared text is null; extra columns name only their keys',
        () {
      final p = EntryPayloads.edit(
        transactionId: 't1',
        changes: const EntryChanges(
            amount: 200,
            note: '  ',
            clearChannel: true,
            fields: {'col_a': 'x', 'col_b': ''}),
        now: now,
        newId: id,
      );
      expect(p['eventId'], isNotEmpty);
      expect(p['transactionId'], 't1');
      expect(p['changes'], {
        'amount': 200,
        'note': null,
        'channelId': null,
        'fields': {'col_a': 'x', 'col_b': null},
      });
    });

    test('status and duplicate items carry their own event id and time', () {
      final s = EntryPayloads.status(
          transactionId: 't1', status: 'void', now: now, newId: id);
      final d = EntryPayloads.duplicate(
          transactionId: 't1',
          action: 'merge',
          keepId: 't0',
          now: now,
          newId: id);
      expect(s['status'], 'void');
      expect(d['keepId'], 't0');
      expect(s['eventId'], isNot(d['eventId']));
      expect(s['occurredAt'], '2026-10-03T09:00:00.000Z');
    });
  });

  group('on the phone', () {
    late AppDatabase db;
    late EntriesRepositoryImpl repo;

    setUp(() async {
      db = AppDatabase.inMemory();
      repo = EntriesRepositoryImpl(
        db: db,
        outbox: OutboxStore(db, nowMs: () => 1),
        state: SyncStateStore(db),
        limit: EntriesLimit(db, SyncStateStore(db)),
        currenciesRepository: CurrenciesRepositoryImpl(
            db: db,
            state: SyncStateStore(db),
            api: _NoApi(),
            networkInfo: _Online()),
        api: _NoApi(),
        networkInfo: _Online(),
        clock: () => now,
        newId: id,
      );
      await ChangesApplier(db).apply({
        'ledgers': [
          {
            'id': 'l1',
            'deleted': false,
            'syncVersion': 1,
            'type': 'payments',
            'showTime': true,
            'configured': true
          },
        ],
        'ledgerColumns': [
          for (final (i, k) in [
            'name',
            'phone',
            'amount',
            'channel',
            'note',
            'date',
            'col_ab12cd34'
          ].indexed)
            {
              'id': 'lc$i',
              'deleted': false,
              'syncVersion': 1,
              'ledgerId': 'l1',
              'key': k,
              'systemKey': k.startsWith('col_') ? null : k,
              'label': {'ar': k == 'col_ab12cd34' ? 'رقم الطاولة' : k},
              'required': k == 'amount' || k == 'date',
              'removable': true,
              'hidden': k == 'phone',
              'sortOrder': i,
            },
        ],
        'channels': [
          {
            'id': 'ch1',
            'deleted': false,
            'syncVersion': 1,
            'key': 'jawwal',
            'isGlobal': true,
            'label': {'ar': 'جوال باي'},
            'kind': 'wallet',
            'aliases': [],
            'enabled': true,
            'sortOrder': 1
          },
          {
            'id': 'ch2',
            'deleted': false,
            'syncVersion': 1,
            'key': 'bank',
            'isGlobal': true,
            'label': {'ar': 'بنك'},
            'kind': 'bank',
            'aliases': [],
            'enabled': true,
            'sortOrder': 2
          },
        ],
        'contacts': [
          {
            'id': 'c1',
            'deleted': false,
            'syncVersion': 1,
            'name': 'أبو أحمد',
            'phone': '0599111222',
            'notes': null,
            'balances': {},
            'lastEntryAt': null
          },
        ],
      });
      final state = SyncStateStore(db);
      await state
          .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'ILS', 'symbol': '₪', 'exponent': 2, 'enabled': true},
        {'code': 'JOD', 'symbol': 'JD', 'exponent': 3, 'enabled': true},
        {'code': 'EUR', 'symbol': '€', 'exponent': 2, 'enabled': false},
      ]);
      // the vendor works in the shekel and the dinar (the form offers only those)
      await state.writeJson(SyncStateStore.settingsKey, {
        'currencies': ['JOD']
      });
    });
    tearDown(() => db.close());

    Future<List<String>> queued() async =>
        [for (final q in await db.select(db.outbox).get()) q.kind];

    test(
        'the form follows the ledger: visible columns in order, extra columns, enabled currencies, channels',
        () async {
      final c = await repo.formContext();
      expect(c.debts, isFalse);
      expect(c.showTime, isTrue);
      expect(c.columns.map((x) => x.key), [
        'name',
        'amount',
        'channel',
        'note',
        'date',
        'col_ab12cd34'
      ]); // phone hidden
      expect(c.extraColumns.single.label, 'رقم الطاولة');
      expect(c.currencies.map((x) => x.code), ['ILS', 'JOD']);
      expect(c.exponentOf('JOD'), 3);
      expect(c.channels.map((x) => x.id), ['ch1', 'ch2']);
    });

    test(
        'adding an entry writes it and queues it together, and it shows in the list at once',
        () async {
      final r = await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03',
          amount: 7500,
          currency: 'ILS',
          name: 'سعيد',
          channelId: 'ch1',
          fields: {'col_ab12cd34': '4'}));
      expect(r.isRight(), isTrue);
      expect(await queued(), ['transaction']);
      final list = await repo.watchEntries(const EntryQuery()).first;
      expect(list.single.name, 'سعيد');
      expect(list.single.amount, 7500);
      expect(list.single.exponent, 2);
      final row = await db.select(db.transactions).getSingle();
      expect(row.fields, {'col_ab12cd34': '4'});
      expect(row.source, 'manual');
    });

    test(
        'a debt for a new customer queues the contact first and creates it on the phone',
        () async {
      await ChangesApplier(db).apply({
        'ledgers': [
          {
            'id': 'l1',
            'deleted': false,
            'syncVersion': 2,
            'type': 'debts',
            'showTime': false,
            'configured': true
          },
        ],
      });
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03',
          amount: 900,
          currency: 'ILS',
          name: 'جديد',
          entryKind: 'debt'));
      expect(await queued(), ['contact', 'transaction']);
      expect((await db.select(db.contacts).get()).map((c) => c.name),
          containsAll(['جديد', 'أبو أحمد']));
    });

    test(
        'the list: voided entries are left out, search by name or phone, a range of days, newest day first',
        () async {
      for (final (i, d) in ['2026-10-01', '2026-10-02', '2026-10-03'].indexed) {
        await repo.addEntry(NewEntry(
            businessDate: d,
            amount: 100 + i,
            currency: 'ILS',
            name: 'زبون $i',
            phone: '059900$i'));
      }
      final all = await repo.watchEntries(const EntryQuery()).first;
      expect(all.map((e) => e.businessDate),
          ['2026-10-03', '2026-10-02', '2026-10-01']);

      expect(
          (await repo.watchEntries(const EntryQuery(search: 'زبون 1')).first)
              .single
              .businessDate,
          '2026-10-02');
      expect(
          (await repo.watchEntries(const EntryQuery(search: '0599002')).first)
              .single
              .name,
          'زبون 2');
      expect(
          (await repo
              .watchEntries(
                  const EntryQuery(from: '2026-10-02', to: '2026-10-03'))
              .first),
          hasLength(2));
      expect((await repo.watchEntries(const EntryQuery(limit: 1)).first),
          hasLength(1));

      await repo.setStatus(all.first.id, 'void');
      expect((await repo.watchEntries(const EntryQuery()).first), hasLength(2));
    });

    test('editing changes the entry here and queues only the changed fields',
        () async {
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03',
          amount: 100,
          currency: 'ILS',
          name: 'قديم',
          note: 'x',
          fields: {'col_ab12cd34': '1'}));
      final id0 = (await db.select(db.transactions).getSingle()).id;
      await repo.editEntry(
          id0,
          const EntryChanges(
              amount: 250, name: 'جديد', fields: {'col_ab12cd34': ''}));
      final row = await db.select(db.transactions).getSingle();
      expect(row.amount, 250);
      expect(row.counterpartyName, 'جديد');
      expect(row.note, 'x'); // untouched
      expect(row.fields, isEmpty); // the cleared extra column
      final edit = (await db.select(db.outbox).get()).last;
      expect(edit.kind, 'transaction.edit');
      expect((edit.payload['changes'] as Map).keys,
          containsAll(['amount', 'counterpartyName', 'fields']));
      expect((edit.payload['changes'] as Map).containsKey('note'), isFalse);
    });

    test('an edit with nothing changed queues nothing', () async {
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03', amount: 100, currency: 'ILS'));
      final id0 = (await db.select(db.transactions).getSingle()).id;
      await repo.editEntry(id0, const EntryChanges());
      expect(await queued(), ['transaction']);
    });

    test('a status change and a duplicate answer are applied here and queued',
        () async {
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03', amount: 100, currency: 'ILS'));
      final id0 = (await db.select(db.transactions).getSingle()).id;
      await repo.setStatus(id0, 'unverified');
      expect(
          (await db.select(db.transactions).getSingle()).status, 'unverified');

      await ChangesApplier(db).apply({
        'transactions': [
          {
            'id': id0,
            'deleted': false,
            'syncVersion': 5,
            'businessDate': '2026-10-03',
            'recordedAt': '2026-10-03T09:00:00Z',
            'amount': 100,
            'currency': 'ILS',
            'status': 'unverified',
            'fields': {},
            'entryKind': 'payment',
            'source': 'manual',
            'duplicateState': 'suspected',
            'duplicateOf': 'other',
            'version': 2,
          },
        ],
      });
      expect(
          (await repo.watchEntries(const EntryQuery()).first)
              .single
              .isDuplicateSuspected,
          isTrue);
      await repo.resolveDuplicate(id0, 'discard');
      expect((await db.select(db.transactions).getSingle()).status, 'void');
      expect(await queued(),
          ['transaction', 'transaction.status', 'transaction.duplicate']);
    });

    test('hiding a channel is queued, and the form stops offering it',
        () async {
      await repo.setChannelHidden('ch2', true);
      expect(await queued(), ['channel.preference']);
      expect((await repo.formContext()).channels.map((c) => c.id), ['ch1']);
      final settings = await repo.watchChannels().first;
      expect(settings.firstWhere((c) => c.id == 'ch2').hidden, isTrue);
    });

    test('contacts are found by name or phone', () async {
      expect((await repo.findContacts('أحمد')).single.id, 'c1');
      expect((await repo.findContacts('0599111')).single.id, 'c1');
      expect(await repo.findContacts('  '), isEmpty);
      expect(await repo.findContacts('لا أحد'), isEmpty);
    });

    test('past notes come back, the most used first, filtered by any word',
        () async {
      Future<List<String>> cashNotes() => repo.noteHistory(person: false);
      expect(await cashNotes(), isEmpty); // nothing preset
      for (final n in [
        'خبز',
        'بسكوت و شوكلاتة',
        ' حليب و قهوة و بسكوت ',
        'حليب و قهوة و بسكوت'
      ]) {
        await repo.addEntry(NewEntry(
            businessDate: '2026-10-03', amount: 100, currency: 'ILS', note: n));
      }
      // a debt's note is not a cash note
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03',
          amount: 100,
          currency: 'ILS',
          contactId: 'c1',
          entryKind: 'debt',
          note: 'دخان'));
      expect(await repo.noteHistory(person: true, contactId: 'c1'), ['دخان']);
      // close spellings are one note
      expect(NoteSuggester.rank(['خبز', 'حليب وشوكلاته', 'حليب و شوكلاتة']),
          ['حليب وشوكلاته', 'خبز']);
      expect(NoteSuggester.filter(['حليب وشوكلاتة'], 'شوك'), ['حليب وشوكلاتة']);
      final history = await cashNotes();
      expect(history, ['حليب و قهوة و بسكوت', 'بسكوت و شوكلاتة', 'خبز']);
      expect(NoteSuggester.filter(history, 'بس'),
          ['حليب و قهوة و بسكوت', 'بسكوت و شوكلاتة']);
      expect(NoteSuggester.filter(history, 'شوكلاته بس'), ['بسكوت و شوكلاتة']);
      expect(NoteSuggester.filter(history, 'خبز'), isEmpty); // typed in full
    });

    group('the form state', () {
      late EntryFormCubit cubit;
      setUp(() {
        cubit = EntryFormCubit(
          getEntryFormContextUseCase:
              GetEntryFormContextUseCase(repository: repo),
          findContactsUseCase: FindContactsUseCase(repository: repo),
          getNoteHistoryUseCase: GetNoteHistoryUseCase(repository: repo),
          addEntryUseCase: AddEntryUseCase(repository: repo),
          editEntryUseCase: EditEntryUseCase(repository: repo),
          clock: () => DateTime(2026, 10, 3, 14, 30),
        );
      });
      tearDown(() => cubit.close());

      test(
          'starts today with the business currency and the time; saving needs a positive amount',
          () async {
        await cubit.startNew();
        expect(cubit.state.date, '2026-10-03');
        expect(cubit.state.currency, 'ILS');
        expect(cubit.state.time, isNotNull);
        expect(cubit.state.canSubmit, isFalse);
        cubit.setAmountText('١٥٠٫٥٠');
        expect(cubit.state.amount, 15050);
        expect(cubit.state.canSubmit, isTrue);
        cubit.setAmountText('abc');
        expect(cubit.state.canSubmit, isFalse);
        cubit.setAmountText('0');
        expect(cubit.state.canSubmit, isFalse);
      });

      test('the amount follows the currency\'s decimals', () async {
        await cubit.startNew();
        cubit.setCurrency('JOD');
        cubit.setAmountText('12.500');
        expect(cubit.state.amount, 12500);
      });

      test(
          'typing a name suggests contacts; picking one fills name, phone and contact',
          () async {
        await cubit.startNew();
        await cubit.setName('أحمد');
        expect(cubit.state.suggestions.single.id, 'c1');
        cubit.pickContact(cubit.state.suggestions.single);
        expect(cubit.state.contactId, 'c1');
        expect(cubit.state.phone, '0599111222');
        await cubit.setName('أحمد 2');
        expect(cubit.state.contactId, isNull); // no longer that contact
      });

      test(
          'submitting saves once and finishes; the time becomes the entry time of day',
          () async {
        await cubit.startNew();
        cubit.setAmountText('10');
        await cubit.submit();
        expect(cubit.state.phase, EntryFormPhase.saved);
        final row = await db.select(db.transactions).getSingle();
        expect(row.amount, 1000);
        expect(row.occurredAt, isNotNull);
      });

      test(
          'a debts form needs a customer and starts as a debt, or a repayment from its own button',
          () async {
        await ChangesApplier(db).apply({
          'ledgers': [
            {
              'id': 'l1',
              'deleted': false,
              'syncVersion': 2,
              'type': 'debts',
              'showTime': false,
              'configured': true
            },
          ],
        });
        await cubit.startNew(kind: 'repayment');
        expect(cubit.state.entryKind, 'repayment');
        cubit.setAmountText('5');
        expect(cubit.state.canSubmit, isFalse);
        await cubit.setName('زبون');
        expect(cubit.state.canSubmit, isTrue);
      });

      test('editing sends only the differences', () async {
        await repo.addEntry(const NewEntry(
            businessDate: '2026-10-03',
            amount: 100,
            currency: 'ILS',
            name: 'قديم'));
        final record = (await repo
            .watchEntry((await db.select(db.transactions).getSingle()).id)
            .first)!;
        await cubit.startEdit(record);
        expect(cubit.state.amount, 100);
        cubit.setAmountText('3');
        await cubit.submit();
        final edit = (await db.select(db.outbox).get()).last;
        expect(edit.kind, 'transaction.edit');
        expect(edit.payload['changes'], {'amount': 300});
      });
    });
  });
}
