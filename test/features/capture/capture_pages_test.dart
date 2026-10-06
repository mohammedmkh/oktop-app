import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/error_model.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_remote_data_source.dart';
import 'package:oktop_app/features/capture/data/models/capture_result_model.dart';
import 'package:oktop_app/features/capture/data/repositories/capture_pages_repository_impl.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/logic/commit_plan.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/capture/presentation/cubit/review_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

// ---- a result in the server's shape (capture-result.schema.json) ----------------------------------------------------

Map<String, dynamic> cell(Object? value,
        {String? raw,
        bool uncertain = false,
        bool missing = false,
        Map<String, dynamic> extra = const {}}) =>
    {
      'raw': raw ?? (value is String ? value : value?.toString()),
      'confidence': uncertain ? 0.4 : 0.95,
      'isUncertain': uncertain,
      'missing': missing,
      'value': value,
      ...extra,
    };

Map<String, dynamic> resultRow(
  int index, {
  String state = 'new',
  bool selected = true,
  String? name,
  String? contactId,
  int? amount,
  bool amountUncertain = false,
  String? phone,
  String? channelId,
  String status = 'confirmed',
  String? note,
}) =>
    {
      'rowIndex': index,
      'state': state,
      'matchedTransactionId': state == 'already_recorded' ? 'tx-old' : null,
      'selected': selected,
      'crossedOut': state == 'crossed_out',
      'fields': {
        'name':
            cell(name, missing: name == null, extra: {'contactId': contactId}),
        'phone': cell(phone, missing: phone == null),
        'amount': cell(amount,
            uncertain: amountUncertain,
            missing: amount == null,
            extra: {'currency': 'ILS'}),
        'channel': cell(channelId, missing: channelId == null),
        'status': cell(status),
        'note': cell(note, missing: note == null),
      },
      'rowConfidence': 0.9,
      'isUncertain': amountUncertain,
      'isDuplicate': false,
      'duplicateCandidates': <Object>[],
    };

Map<String, dynamic> resultJson(List<Map<String, dynamic>> rows,
        {String kind = 'new',
        String? suggested,
        List<String> written = const []}) =>
    {
      'captureId': 'cap1',
      'businessDate': '2026-10-01',
      'status': 'ready',
      'instructionsVersion': 'v1',
      'page': {
        'kind': kind,
        'continuation': null,
        'warnings': [
          for (final d in written)
            {'code': 'written_date_mismatch', 'writtenDate': d}
        ],
        'suggestedDate': suggested,
        'total': null,
      },
      'rows': rows,
    };

// ---- fakes -----------------------------------------------------------------------------------------------------------

class FakeNetwork implements NetworkInfo {
  bool connected = true;
  @override
  Future<bool> get isConnected async => connected;
}

class FakeApi implements ApiConsumer {
  @override
  Future put(String path, {data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
  Object? error;
  Map<String, dynamic> pageAnswer = {};
  final paths = <String>[];

  @override
  Future post(String path,
      {data,
      Map<String, dynamic>? queryParameters,
      bool isFormData = false}) async {
    paths.add(path);
    if (error != null) throw error!;
    return path.endsWith('retry') ? pageAnswer['capture'] : pageAnswer;
  }

  @override
  Future get(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    paths.add(path);
    if (error != null) throw error!;
    return pageAnswer;
  }

  @override
  Future patch(String path,
          {data,
          Map<String, dynamic>? queryParameters,
          bool isFormData = false}) =>
      throw UnimplementedError();
  @override
  Future delete(String path,
          {Object? data, Map<String, dynamic>? queryParameters}) =>
      throw UnimplementedError();
}

ReviewRow row(int i,
        {bool selected = true,
        String name = 'أبو أحمد',
        int? amount = 5000,
        String phone = '',
        String? channelId,
        String? contactId,
        String date = '2026-10-01',
        String status = 'confirmed'}) =>
    ReviewRow(
      rowIndex: i,
      state: ResultRowState.fresh,
      matchedTransactionId: null,
      selected: selected,
      name: name,
      contactId: contactId,
      phone: phone,
      amount: amount,
      currency: 'ILS',
      channelId: channelId,
      status: status,
      note: '',
      businessDate: date,
      doubtful: const {},
      confirmed: true,
    );

void main() {
  group('reading the result', () {
    test('rows, doubts, page warnings and the matched contact are read', () {
      final result = CaptureResultModel.fromJson(resultJson(
        [
          resultRow(0,
              name: 'أبو أحمد',
              contactId: 'c1',
              amount: 15050,
              channelId: 'ch1'),
          resultRow(1, name: 'سعيد', amount: 9900, amountUncertain: true),
          resultRow(2,
              state: 'already_recorded',
              selected: false,
              name: 'منى',
              amount: 100),
        ],
        kind: 'possible_wrong_date',
        suggested: '2026-09-30',
        written: ['2026-09-29'],
      ));
      expect(result.rows, hasLength(3));
      expect(result.rows[0].amount.value, 15050);
      expect(result.rows[0].contactId, 'c1');
      expect(result.rows[0].channel.value, 'ch1');
      expect(result.rows[1].amount.isUncertain, isTrue);
      expect(result.rows[2].state, ResultRowState.alreadyRecorded);
      expect(result.rows[2].selected, isFalse);
      expect(result.page.kind, PageKind.possibleWrongDate);
      expect(result.page.suggestedDate, '2026-09-30');
      expect(result.page.writtenDates, ['2026-09-29']);
    });

    test('an empty cell and a missing amount are read without crashing', () {
      final result = CaptureResultModel.fromJson(resultJson([resultRow(0)]));
      final r =
          ReviewRow.fromResult(result.rows.single, pageDate: '2026-10-01');
      expect(r.amount, isNull);
      expect(r.name, '');
      expect(r.doubtful,
          contains(ReviewField.amount)); // no amount is always in doubt
      expect(r.canSave(debts: false), isFalse);
    });

    test(
        'an edited cell is no longer in doubt, and a new name drops the matched contact',
        () {
      final result = CaptureResultModel.fromJson(resultJson([
        resultRow(0,
            name: 'أبو أحمد',
            contactId: 'c1',
            amount: 100,
            amountUncertain: true)
      ]));
      var r = ReviewRow.fromResult(result.rows.single, pageDate: '2026-10-01');
      expect(r.doubtful, contains(ReviewField.amount));
      r = r.edit(amount: 120);
      expect(r.doubtful, isNot(contains(ReviewField.amount)));
      expect(r.contactId, 'c1');
      r = r.edit(name: 'شخص آخر');
      expect(r.contactId, isNull);
    });
  });

  group('the commit plan', () {
    var n = 0;
    String id() => 'id${++n}';
    setUp(() => n = 0);
    final now = DateTime.utc(2026, 10, 3, 9);

    test(
        'payments: one transaction per saved line, each with its own day; the page commit lists every line',
        () {
      final plan = CommitPlan.build(
        captureId: 'cap1',
        rows: [
          row(0, channelId: 'ch1', phone: '0599', date: '2026-10-01'),
          row(1, selected: false),
          row(2, date: '2026-09-30', status: 'unverified'),
        ],
        debts: false,
        defaultCurrency: 'ILS',
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(plan.contacts, isEmpty);
      expect(plan.transactions.map((t) => t['captureRowIndex']), [0, 2]);
      expect(plan.transactions[0]['channelId'], 'ch1');
      expect(plan.transactions[0].containsKey('entryKind'),
          isFalse); // a payments ledger takes none
      expect(plan.transactions[1]['businessDate'], '2026-09-30');
      expect(plan.transactions[1]['status'], 'unverified');
      expect(plan.transactions[0]['recordedAt'], '2026-10-03T09:00:00.000Z');

      final rows = (plan.commit['rows'] as List).cast<Map<String, dynamic>>();
      expect(rows.map((r) => r['rowIndex']), [0, 1, 2]);
      expect(rows[0]['transactionId'], plan.transactions[0]['id']);
      expect(rows[1]['transactionId'], isNull);
      expect(rows[1]['final'], {'currency': 'ILS'});
      expect(plan.commit['captureId'], 'cap1');
    });

    test('a line without a usable amount is not saved even if it is on', () {
      final plan = CommitPlan.build(
        captureId: 'cap1',
        rows: [row(0, amount: null), row(1, amount: 0)],
        debts: false,
        defaultCurrency: 'ILS',
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(plan.transactions, isEmpty);
    });

    test(
        'debts: a new customer is created once, even for two lines; an existing one is reused',
        () {
      final plan = CommitPlan.build(
        captureId: 'cap1',
        rows: [
          row(0, name: 'أبو سامي', phone: '0598'),
          row(1, name: 'أبو سامي', phone: '0598'),
          row(2, name: 'سلمى', phone: '0597'),
          row(3, name: 'سلمى ', phone: ''),
        ],
        debts: true,
        defaultCurrency: 'ILS',
        knownContacts: const [
          KnownContact(id: 'known', name: 'سلمى', phone: '0597')
        ],
        now: now,
        newId: id,
      );
      expect(plan.contacts, hasLength(1));
      expect(plan.contacts.single['name'], 'أبو سامي');
      final newId = plan.contacts.single['id'];
      expect(plan.transactions[0]['contactId'], newId);
      expect(plan.transactions[1]['contactId'], newId);
      expect(plan.transactions[2]['contactId'], 'known');
      expect(plan.transactions[3]['contactId'],
          'known'); // same name, no phone typed
      expect(
          plan.transactions.every(
              (t) => t['entryKind'] == 'debt' && t['status'] == 'confirmed'),
          isTrue);
      expect(
          plan.transactions.every((t) => !t.containsKey('channelId')), isTrue);
    });

    test('debts: a line with no customer is not saved', () {
      final plan = CommitPlan.build(
        captureId: 'cap1',
        rows: [row(0, name: '  ')],
        debts: true,
        defaultCurrency: 'ILS',
        knownContacts: const [],
        now: now,
        newId: id,
      );
      expect(plan.transactions, isEmpty);
      expect(plan.contacts, isEmpty);
    });
  });

  group('the pages on the phone', () {
    late AppDatabase db;
    late FakeApi api;
    late FakeNetwork network;
    late CapturePagesRepositoryImpl repo;
    var n = 0;

    setUp(() async {
      n = 0;
      db = AppDatabase.inMemory();
      api = FakeApi();
      network = FakeNetwork();
      repo = CapturePagesRepositoryImpl(
        networkInfo: network,
        remote: CaptureRemoteDataSource(api),
        db: db,
        outbox: OutboxStore(db, nowMs: () => 1),
        applier: ChangesApplier(db),
        state: SyncStateStore(db),
        limit: EntriesLimit(db, SyncStateStore(db)),
        clock: () => DateTime.utc(2026, 10, 3, 9),
        newId: () => 'new${++n}',
      );
      await ChangesApplier(db).apply({
        'ledgers': [
          {
            'id': 'l1',
            'deleted': false,
            'syncVersion': 1,
            'type': 'payments',
            'showTime': false,
            'configured': true
          },
        ],
        'ledgerColumns': [
          for (final (i, k)
              in ['name', 'phone', 'amount', 'channel', 'note', 'date'].indexed)
            {
              'id': 'lc$i',
              'deleted': false,
              'syncVersion': 1,
              'ledgerId': 'l1',
              'key': k,
              'systemKey': k,
              'label': {'ar': k},
              'required': false,
              'removable': true,
              'hidden': k == 'note',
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
        'channelPreferences': [
          {'id': 'ch2', 'deleted': false, 'syncVersion': 1, 'hidden': true},
        ],
      });
      final state = SyncStateStore(db);
      await state
          .writeJson(SyncStateStore.tenantKey, {'id': 't', 'currency': 'ILS'});
      await state.writeJson(SyncStateStore.currenciesKey, [
        {'code': 'ILS', 'exponent': 2},
        {'code': 'JOD', 'exponent': 3},
      ]);
      await db.into(db.captures).insert(CapturesCompanion.insert(
          id: 'cap1',
          businessDate: '2026-10-01',
          takenAt: '2026-10-01T08:00:00Z',
          status: 'ready'));
    });
    tearDown(() => db.close());

    test(
        'the review context follows the ledger: shown columns, visible channels, currencies',
        () async {
      final c = await repo.reviewContext();
      expect(c.debts, isFalse);
      expect(c.showName, isTrue);
      expect(c.showNote, isFalse); // the vendor hid it
      expect(
          c.channels.map((x) => x.id), ['ch1']); // ch2 is hidden by the vendor
      expect(c.exponents['JOD'], 3);
      expect(c.currency, 'ILS');
    });

    test(
        'saving writes the entries and the queue together, with the commit last',
        () async {
      final result = await repo.save(captureId: 'cap1', rows: [
        row(0, channelId: 'ch1'),
        row(1, selected: false),
        row(2, name: 'سعيد', amount: 12345)
      ]);
      expect(result.isRight(), isTrue);

      final txs = await (db.select(db.transactions)..orderBy([])).get();
      expect(txs, hasLength(2));
      expect(txs.every((t) => t.source == 'capture' && t.captureId == 'cap1'),
          isTrue);
      expect(txs.map((t) => t.amount), containsAll([5000, 12345]));

      final queue = await db.select(db.outbox).get();
      expect(queue.map((q) => q.kind),
          ['transaction', 'transaction', 'capture.commit']);
      expect((await db.select(db.captures).getSingle()).status, 'committed');
    });

    test('saving a debts page also queues the new customer before the entries',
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
      await repo
          .save(captureId: 'cap1', rows: [row(0, name: 'جديد', phone: '0591')]);
      final queue = await db.select(db.outbox).get();
      expect(queue.map((q) => q.kind),
          ['contact', 'transaction', 'capture.commit']);
      expect((await db.select(db.contacts).getSingle()).name, 'جديد');
      final tx = await db.select(db.transactions).getSingle();
      expect(tx.entryKind, 'debt');
      expect(tx.contactId, queue.first.payload['id']);
    });

    test('undo voids the page\'s entries on the phone and queues one undo',
        () async {
      await repo.save(captureId: 'cap1', rows: [row(0), row(1)]);
      await repo.undo('cap1');
      final txs = await db.select(db.transactions).get();
      expect(txs.every((t) => t.status == 'void'), isTrue);
      expect((await db.select(db.captures).getSingle()).status, 'undone');
      expect((await db.select(db.outbox).get()).last.kind, 'capture.undo');
    });

    test('upload keeps the page the server answered and needs internet',
        () async {
      api.pageAnswer = {
        'capture': {
          'id': 'cap9',
          'businessDate': '2026-10-02',
          'takenAt': '2026-10-02T08:00:00.000Z',
          'status': 'queued',
          'pageKind': null,
          'errorCode': null,
          'imageDeleted': false,
          'committedAt': null,
        },
        'sameImage': false,
      };
      network.connected = false;
      var result = await repo.upload(
          id: 'cap9',
          path: '/none.jpg',
          businessDate: '2026-10-02',
          takenAt: DateTime.utc(2026, 10, 2));
      expect(result.fold((f) => f.code, (_) => ''), 'NETWORK_ERROR');

      // the file does not exist in a test: only the failure path and the storing are checked through retry
      network.connected = true;
      api.pageAnswer = {'capture': api.pageAnswer['capture']};
      result = await repo.retry('cap9');
      expect(result.isRight(), isTrue);
      final page =
          (await repo.watchPages().first).firstWhere((p) => p.id == 'cap9');
      expect(page.status, CaptureStatus.queued);
    });

    test('an upload refused by the plan comes back as its code', () async {
      api.error = ServerException(
          const ErrorModel(code: 'LIMIT_EXCEEDED', status: 403));
      final result = await repo.retry('cap1');
      expect(result.fold((f) => f.code, (_) => ''), 'LIMIT_EXCEEDED');
    });

    test('the result is fetched once and then read from the phone', () async {
      api.pageAnswer = {
        'id': 'cap1',
        'result': resultJson([resultRow(0, name: 'أبو أحمد', amount: 100)])
      };
      var result = await repo.loadResult('cap1');
      expect(result.isRight(), isTrue);
      expect(api.paths, hasLength(1));

      network.connected = false;
      result = await repo.loadResult('cap1');
      expect(result.isRight(), isTrue);
      expect(api.paths, hasLength(1));
    });

    test('a page that is not read yet has no result to review', () async {
      api.pageAnswer = {'id': 'cap1', 'result': null};
      final result = await repo.loadResult('cap1');
      expect(result.fold((f) => f.code, (_) => ''), 'capture_not_ready');
    });

    test('a pull keeps the stored result of a page', () async {
      api.pageAnswer = {
        'id': 'cap1',
        'result': resultJson([resultRow(0, amount: 100)])
      };
      await repo.loadResult('cap1');
      await ChangesApplier(db).apply({
        'captures': [
          {
            'id': 'cap1',
            'deleted': false,
            'syncVersion': 9,
            'businessDate': '2026-10-01',
            'takenAt': '2026-10-01T08:00:00Z',
            'status': 'ready',
            'pageKind': 'new',
            'errorCode': null,
            'hasResult': true,
            'imageDeleted': false,
            'committedAt': null
          },
        ],
      });
      expect((await db.select(db.captures).getSingle()).resultJson, isNotNull);
    });

    group('the review screen state', () {
      late ReviewCubit cubit;
      setUp(() {
        api.pageAnswer = {
          'id': 'cap1',
          'result': resultJson([
            resultRow(0, name: 'أبو أحمد', amount: 15050, channelId: 'ch1'),
            resultRow(1, name: 'سعيد', amount: 9900, amountUncertain: true),
            resultRow(2,
                state: 'already_recorded',
                selected: false,
                name: 'منى',
                amount: 100),
            resultRow(3, selected: true), // no amount at all
          ]),
        };
        cubit = ReviewCubit(
          loadResultUseCase: LoadResultUseCase(repository: repo),
          getReviewContextUseCase: GetReviewContextUseCase(repository: repo),
          savePageUseCase: SavePageUseCase(repository: repo),
        );
      });
      tearDown(() => cubit.close());

      test(
          'loads the rows; only complete selected lines count; a faded line can be brought back',
          () async {
        await cubit.load('cap1');
        expect(cubit.state.phase, ReviewPhase.ready);
        expect(cubit.state.rows, hasLength(4));
        // row 0 is sure and plain: nothing to confirm; row 1 is in doubt: it waits for a tap; row 3 has no amount
        expect(cubit.state.saveCount, 1);
        expect(cubit.state.awaitingCount, 1);
        expect(cubit.state.canSaveNow, isFalse);
        expect(cubit.state.rowNeedsFix(cubit.state.rows[3]), isTrue);

        cubit.confirm(1);
        expect(cubit.state.saveCount, 2);
        expect(cubit.state.canSaveNow, isTrue);

        cubit.setSelected(2, true);
        expect(cubit.state.saveCount, 3);
      });

      test('typing an amount uses the currency\'s decimals; garbage clears it',
          () async {
        await cubit.load('cap1');
        cubit.setAmountText(3, '١٢٣٫٥٠');
        expect(cubit.state.rows[3].amount, 12350);
        cubit.confirm(1);
        cubit.confirm(3);
        expect(cubit.state.saveCount, 3);
        cubit.setAmountText(3, 'abc');
        expect(cubit.state.rows[3].amount, isNull);
        cubit.setAmountText(3, '0');
        expect(cubit.state.rows[3].amount, isNull);
      });

      test('one date for all lines, or a different day for one line', () async {
        await cubit.load('cap1');
        cubit.setDateForAll('2026-09-30');
        expect(cubit.state.rows.every((r) => r.businessDate == '2026-09-30'),
            isTrue);
        cubit.setDate(1, '2026-09-25');
        expect(cubit.state.rows[1].businessDate, '2026-09-25');
        expect(cubit.state.rows[0].businessDate, '2026-09-30');
      });

      test('saving ends the review; nothing is saved when no line is complete',
          () async {
        await cubit.load('cap1');
        await cubit.save(); // a line is still waiting for its confirmation: nothing is saved
        expect(cubit.state.phase, ReviewPhase.ready);
        expect(await db.select(db.transactions).get(), isEmpty);
        cubit.confirm(1);
        await cubit.save();
        expect(cubit.state.phase, ReviewPhase.saved);
        expect(await db.select(db.transactions).get(), hasLength(2));

        final empty = ReviewCubit(
          loadResultUseCase: LoadResultUseCase(repository: repo),
          getReviewContextUseCase: GetReviewContextUseCase(repository: repo),
          savePageUseCase: SavePageUseCase(repository: repo),
        );
        await empty.load('cap1');
        for (final r in empty.state.rows) {
          empty.setSelected(r.rowIndex, false);
        }
        await empty.save();
        expect(empty.state.phase, ReviewPhase.ready);
        await empty.close();
      });

      test('a result that cannot be loaded shows its code', () async {
        network.connected = false;
        await db
            .update(db.captures)
            .write(const CapturesCompanion(resultJson: Value(null)));
        await cubit.load('cap1');
        expect(cubit.state.phase, ReviewPhase.failed);
        expect(cubit.state.failureCode, 'NETWORK_ERROR');
      });
    });
  });

  test(
      'the result JSON of the contract round-trips through jsonEncode (cached text)',
      () {
    final text = jsonEncode(resultJson([resultRow(0, amount: 1)]));
    expect(
        CaptureResultModel.fromJson(jsonDecode(text) as Map<String, dynamic>)
            .rows,
        hasLength(1));
  });
}
