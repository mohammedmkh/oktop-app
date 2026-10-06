import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/data/models/capture_result_model.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/currencies/data/repositories/currencies_repository_impl.dart';
import 'package:oktop_app/features/entries/data/repositories/entries_repository_impl.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/presentation/cubit/trash_cubit.dart';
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
  Future delete(String path, {Object? data, Map<String, dynamic>? queryParameters}) async {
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

Map<String, dynamic> cell(Object? value, {bool missing = false, Map<String, Object?>? extra}) => {
      'raw': value is String ? value : null,
      'value': value,
      'confidence': 0.95,
      'isUncertain': false,
      'missing': missing,
      ...?extra,
    };

ReviewRow review({String? phone, String? note}) {
  final row = {
    'rowIndex': 0,
    'state': 'new',
    'matchedTransactionId': null,
    'selected': true,
    'crossedOut': false,
    'fields': {
      'name': cell(null, missing: true, extra: {'contactId': null}),
      'phone': cell(phone, missing: phone == null),
      'amount': cell(1000, extra: {'currency': 'ILS'}),
      'channel': cell('ch1'),
      'status': cell('unverified'),
      'note': cell(note, missing: note == null),
      'kind': cell('payment'),
    },
    'rowConfidence': 0.9,
    'isUncertain': false,
    'isDuplicate': false,
    'duplicateCandidates': <Object>[],
  };
  return ReviewRow.fromResult(
      CaptureResultModel.fromJson({
        'captureId': 'cap1',
        'businessDate': '2026-10-01',
        'status': 'ready',
        'instructionsVersion': 'v3',
        'page': {
          'kind': 'new',
          'continuation': null,
          'warnings': <Object>[],
          'suggestedDate': null,
          'total': null,
        },
        'rows': [row],
      }).rows.single,
      pageDate: '2026-10-01');
}

void main() {
  group('the review line', () {
    test('a phone on the page goes to the note; the app asks for no phone, channel or status', () {
      final r = review(phone: '0599123456', note: 'بنك فلسطين');
      expect(r.phone, '');
      expect(r.note, 'بنك فلسطين - 0599123456');
      expect(r.channelId, isNull);
      expect(r.status, 'confirmed');
    });

    test('a phone alone becomes the note; no phone leaves the note as it is', () {
      expect(review(phone: '0599123456').note, '0599123456');
      expect(review(note: 'فطور').note, 'فطور');
    });

    test('a very long note read from a page is cut at the cap', () {
      final r = review(note: 'ا' * 900);
      expect(r.note.length, maxNoteText);
    });
  });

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
      await state.writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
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
          businessDate: '2026-10-03', amount: 500, currency: 'ILS', note: 'فطور'));
      final id = (await db.select(db.transactions).getSingle()).id;
      await repo.setStatus(id, 'void');
      return id;
    }

    Future<void> markAllSent() => db.delete(db.outbox).go();

    test('a cancelled entry leaves the records and shows in the trash', () async {
      final id = await addVoided();
      expect(await repo.watchEntries(const EntryQuery()).first, isEmpty);
      final trash = await repo.watchVoided().first;
      expect(trash.single.id, id);
      expect(trash.single.note, 'فطور');
    });

    test('a cancelled entry can be edited and stays cancelled', () async {
      final id = await addVoided();
      await repo.editEntry(id, const EntryChanges(note: 'غداء'));
      final row = await db.select(db.transactions).getSingle();
      expect(row.note, 'غداء');
      expect(row.status, 'void');
    });

    test('erasing an entry the server never received drops it and its queue, with no request', () async {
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

    test('changes still waiting to be sent: refused, nothing is lost', () async {
      final id = await addVoided();
      // the entry itself was sent, but its cancel is still queued
      await (db.delete(db.outbox)..where((t) => t.kind.equals('transaction'))).go();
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

    test('the records filter by kind and by the page that made the entries', () async {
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
    EntryItem item(String kind, int amount, {String currency = 'ILS'}) => EntryItem(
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

    test('a day total counts income and repayments in, expenses out, and leaves debts out', () {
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

  group('the trash screen state', () {
    test('emptying it erases each entry and counts the ones that could not go', () async {
      final repo = _FakeRepo();
      final cubit = TrashCubit(
        watchVoidedUseCase: WatchVoidedEntriesUseCase(repository: repo),
        deleteForeverUseCase: DeleteEntryForeverUseCase(repository: repo),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.entries, hasLength(3));
      await cubit.emptyAll();
      expect(repo.erased, ['a', 'b', 'c']);
      expect(cubit.state.failedCount, 1); // 'b' needs the internet
      expect(cubit.state.working, isFalse);
      await cubit.close();
    });
  });
}

class _FakeRepo extends EntriesRepository {
  final erased = <String>[];

  EntryItem _e(String id) => EntryItem(
        id: id,
        businessDate: '2026-10-03',
        name: '',
        phone: '',
        amount: 100,
        currency: 'ILS',
        exponent: 2,
        status: 'void',
        entryKind: 'payment',
        isDuplicateSuspected: false,
      );

  @override
  Stream<List<EntryItem>> watchVoided() => Stream.value([_e('a'), _e('b'), _e('c')]);

  @override
  Future<Either<Failure, void>> deleteForever(String id) async {
    erased.add(id);
    return id == 'b' ? Left(Failure(code: 'NETWORK_ERROR')) : const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('not used in this test');
}
