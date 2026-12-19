import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/presentation/views/ledger_view.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/l10n/app_localizations_ar.dart';

class _Api implements ApiConsumer {
  final deleted = <String>[];
  Object? deleteError;
  @override
  Future delete(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    if (deleteError != null) throw deleteError!;
    deleted.add(path);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('not used in this test');
}

class _Net implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

void main() {
  group('the records and the trash', () {
    late AppDatabase db;
    late EntriesRepositoryImpl repo;
    late _Api api;
    late _Net net;
    var n = 0;

    setUp(() async {
      n = 0;
      db = AppDatabase.inMemory();
      api = _Api();
      net = _Net();
      final state = SyncStateStore(db);
      await state
          .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'ILS', 'symbol': '₪', 'exponent': 2, 'enabled': true},
      ]);
      repo = EntriesRepositoryImpl(
        db: db,
        outbox: OutboxStore(db, nowMs: () => 1),
        state: state,
        limit: EntriesLimit(db, state),
        currenciesRepository: CurrenciesRepositoryImpl(
            db: db, state: state, api: api, networkInfo: net),
        api: api,
        networkInfo: net,
        clock: () => DateTime.utc(2026, 10, 3, 9),
        newId: () => 'id${++n}',
      );
    });
    tearDown(() => db.close());

    Future<String> addVoided() async {
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03',
          amount: 500,
          currency: 'ILS',
          note: 'فطور'));
      final id = (await db.select(db.transactions).getSingle()).id;
      await repo.setStatus(id, 'void');
      return id;
    }

    Future<void> markAllSent() => db.delete(db.outbox).go();

    test('a cancelled entry leaves the records, and undoing it brings it back',
        () async {
      final id = await addVoided();
      expect(await repo.watchEntries(const EntryQuery()).first, isEmpty);
      await repo.setStatus(id, 'confirmed');
      expect((await repo.watchEntries(const EntryQuery()).first).single.id, id);
    });

    test('a cancelled entry can be edited and stays cancelled', () async {
      final id = await addVoided();
      await repo.editEntry(id, const EntryChanges(note: 'غداء'));
      final row = await db.select(db.transactions).getSingle();
      expect(row.note, 'غداء');
      expect(row.status, 'void');
    });

    test(
        'erasing an entry the server never received drops it and its queue, with no request',
        () async {
      await addVoided();
      final id = (await db.select(db.transactions).getSingle()).id;
      final result = await repo.deleteForever(id);
      expect(result.isRight(), isTrue);
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(await db.select(db.outbox).get(), isEmpty);
      expect(api.deleted, isEmpty);
    });

    test('erasing a sent entry asks the server, then drops it here', () async {
      final id = await addVoided();
      await markAllSent();
      final result = await repo.deleteForever(id);
      expect(result.isRight(), isTrue);
      expect(api.deleted, ['v1/transactions/$id']);
      expect(await db.select(db.transactions).get(), isEmpty);
    });

    test('changes still waiting to be sent: refused, nothing is lost',
        () async {
      final id = await addVoided();
      // the entry itself was sent, but its cancel is still queued
      await (db.delete(db.outbox)..where((t) => t.kind.equals('transaction')))
          .go();
      final result = await repo.deleteForever(id);
      expect(result.fold((f) => f.code, (_) => ''), 'UNSENT_DATA');
      expect(await db.select(db.transactions).get(), hasLength(1));
    });

    test('no internet: refused and the entry stays', () async {
      final id = await addVoided();
      await markAllSent();
      net.connected = false;
      final result = await repo.deleteForever(id);
      expect(result.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');
      expect(await db.select(db.transactions).get(), hasLength(1));
    });

    test('the server no longer has it: the phone drops its copy too', () async {
      final id = await addVoided();
      await markAllSent();
      api.deleteError =
          ServerException(const ErrorModel(code: 'NOT_FOUND', status: 404));
      final result = await repo.deleteForever(id);
      expect(result.isRight(), isTrue);
      expect(await db.select(db.transactions).get(), isEmpty);
    });

    test('an entry that is not cancelled is never erased', () async {
      await repo.addEntry(const NewEntry(
          businessDate: '2026-10-03', amount: 500, currency: 'ILS'));
      final id = (await db.select(db.transactions).getSingle()).id;
      final result = await repo.deleteForever(id);
      expect(result.fold((f) => f.code, (_) => ''), 'CONFLICT');
      expect(await db.select(db.transactions).get(), hasLength(1));
    });

    test('the records filter by kind and by the page that made the entries',
        () async {
      Map<String, dynamic> tx(String id, String kind, {String? capture}) => {
            'id': id,
            'deleted': false,
            'syncVersion': 1,
            'businessDate': '2026-10-03',
            'recordedAt': '2026-10-03T09:00:00Z',
            'amount': 100,
            'currency': 'ILS',
            'status': 'confirmed',
            'fields': {},
            'entryKind': kind,
            'source': capture == null ? 'manual' : 'capture',
            'captureId': capture,
            'duplicateState': 'none',
            'version': 1,
          };
      await ChangesApplier(db).apply({
        'transactions': [
          tx('a', 'payment'),
          tx('b', 'expense'),
          tx('c', 'expense', capture: 'cap9'),
        ],
      });
      final expenses =
          await repo.watchEntries(const EntryQuery(kinds: {'expense'})).first;
      expect(expenses.map((e) => e.id).toSet(), {'b', 'c'});
      final page =
          await repo.watchEntries(const EntryQuery(captureId: 'cap9')).first;
      expect(page.single.id, 'c');
      expect(page.single.source, 'capture');
    });
  });

  group('the records screen', () {
    final t = AppLocalizationsAr();
    EntryItem item(String kind, int amount, {String currency = 'ILS'}) =>
        EntryItem(
          id: kind + amount.toString(),
          businessDate: '2026-10-03',
          name: '',
          phone: '',
          amount: amount,
          currency: currency,
          exponent: 2,
          status: 'confirmed',
          entryKind: kind,
          isDuplicateSuspected: false,
        );

    test('a day is today, yesterday, or its weekday', () {
      final now = DateTime(2026, 10, 6, 14);
      expect(ledgerDayLabel(t, '2026-10-06', now), contains('اليوم'));
      expect(ledgerDayLabel(t, '2026-10-05', now), contains('أمس'));
      // 2026-10-02 is a Friday
      expect(ledgerDayLabel(t, '2026-10-02', now), contains('الجمعة'));
    });

    test(
        'a day total counts income and repayments in, expenses out, and leaves debts out',
        () {
      final text = ledgerDayTotals(t, [
        item('payment', 10000),
        item('repayment', 5000),
        item('expense', 2000),
        item('debt', 99999),
      ]);
      expect(text, contains('150.00 ILS'));
      expect(text, contains('20.00 ILS'));
      expect(text, isNot(contains('999')));
    });
  });
}
