import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_remote_data_source.dart';
import 'package:oktop_app/features/capture/data/models/capture_result_model.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/logic/commit_plan.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart'
    show ChannelOption;
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:uuid/uuid.dart';

class CapturePagesRepositoryImpl extends CapturePagesRepository {
  CapturePagesRepositoryImpl({
    required this.networkInfo,
    required this.remote,
    required this.db,
    required this.outbox,
    required this.applier,
    required this.state,
    required this.limit,
    DateTime Function()? clock,
    String Function()? newId,
  })  : _clock = clock ?? DateTime.now,
        _newId = newId ?? (() => const Uuid().v7());

  final NetworkInfo networkInfo;
  final CaptureRemoteDataSource remote;
  final AppDatabase db;
  final OutboxStore outbox;
  final ChangesApplier applier;
  final SyncStateStore state;
  final EntriesLimit limit;
  final DateTime Function() _clock;
  final String Function() _newId;

  @override
  Stream<List<CapturePage>> watchPages() =>
      (db.select(db.captures)..orderBy([(t) => OrderingTerm.desc(t.takenAt)]))
          .watch()
          .map((rows) => [
                for (final r in rows)
                  CapturePage(
                    id: r.id,
                    businessDate: r.businessDate,
                    takenAt: DateTime.parse(r.takenAt).toLocal(),
                    status: CaptureStatus.parse(r.status),
                    errorCode: r.errorCode,
                    hasResult: r.hasResult,
                  ),
              ]);

  @override
  Future<Either<Failure, void>> upload({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  }) =>
      _online(() async {
        final answer = await remote.upload(
            id: id, path: path, businessDate: businessDate, takenAt: takenAt);
        await _storePage(answer['capture'] as Map<String, dynamic>);
      });

  @override
  Future<Either<Failure, void>> retry(String id) => _online(() async {
        await _storePage(await remote.retry(id));
      });

  @override
  Future<Either<Failure, CaptureResult>> loadResult(String id) async {
    try {
      final row = await (db.select(db.captures)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      var json = row?.resultJson;
      if (json == null) {
        if (!await networkInfo.isConnected) {
          return Left(Failure(code: 'NETWORK_ERROR'));
        }
        final page = await remote.get(id);
        final result = page['result'];
        if (result == null) return Left(Failure(code: 'capture_not_ready'));
        json = jsonEncode(result);
        await (db.update(db.captures)..where((t) => t.id.equals(id)))
            .write(CapturesCompanion(resultJson: Value(json)));
      }
      return Right(CaptureResultModel.fromJson(
          jsonDecode(json) as Map<String, dynamic>));
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<ReviewContext> reviewContext() async {
    final ledger = await (db.select(db.ledgers)..limit(1)).getSingleOrNull();
    final columns = await (db.select(db.ledgerColumns)
          ..where((t) => t.hidden.equals(false)))
        .get();
    final shown = {
      for (final c in columns)
        if (c.systemKey != null) c.systemKey!
    };

    final prefs = {
      for (final p in await db.select(db.channelPreferences).get())
        p.channelId: p.hidden,
    };
    final channels = [
      for (final c in await (db.select(db.channels)
            ..where((t) => t.enabled.equals(true))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get())
        if (prefs[c.id] != true)
          ChannelOption(
              id: c.id, label: c.label['ar']?.toString() ?? c.key ?? ''),
    ];

    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    return ReviewContext(
      debts: ledger?.type == 'debts',
      showName: shown.contains('name'),
      showChannel: shown.contains('channel'),
      showPhone: shown.contains('phone'),
      showNote: shown.contains('note'),
      channels: channels,
      exponents: {
        if (currencies is List)
          for (final c in currencies.cast<Map<String, dynamic>>())
            c['code'] as String: (c['exponent'] as num).toInt(),
      },
      currency: tenant is Map ? tenant['currency'] as String? ?? '' : '',
    );
  }

  @override
  Future<Either<Failure, void>> save({
    required String captureId,
    required List<ReviewRow> rows,
  }) async {
    try {
      // the plan's cap on entries: the lines about to be saved must fit
      final limited = await limit.reached(
          adding: rows.where((r) => r.selected && r.confirmed).length);
      if (limited != null) return Left(limited);
      final context = await reviewContext();
      final plan = CommitPlan.build(
        captureId: captureId,
        rows: rows,
        debts: context.debts,
        defaultCurrency: context.currency,
        knownContacts: [
          for (final c in await db.select(db.contacts).get())
            KnownContact(id: c.id, name: c.name, phone: c.phone),
        ],
        now: _clock(),
        newId: _newId,
      );
      final nowIso = _clock().toUtc().toIso8601String();
      // everything of the page — its contacts, entries and the commit — is written together or not at all
      await db.transaction(() async {
        for (final c in plan.contacts) {
          await outbox.record(
            kind: 'contact',
            payload: c,
            applyLocal: () => db.into(db.contacts).insertOnConflictUpdate(
                  ContactsCompanion.insert(
                    id: c['id'] as String,
                    name: c['name'] as String,
                    phone: Value(c['phone'] as String?),
                  ),
                ),
          );
        }
        for (final t in plan.transactions) {
          await outbox.record(
            kind: 'transaction',
            payload: t,
            applyLocal: () => db
                .into(db.transactions)
                .insertOnConflictUpdate(_transactionRow(t)),
          );
        }
        await outbox.record(
          kind: 'capture.commit',
          payload: plan.commit,
          applyLocal: () => (db.update(db.captures)
                ..where((t) => t.id.equals(captureId)))
              .write(CapturesCompanion(
            status: const Value('committed'),
            committedAt: Value(nowIso),
          )),
        );
      });
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> undo(String captureId) async {
    try {
      await outbox.record(
        kind: 'capture.undo',
        payload: {
          'captureId': captureId,
          'occurredAt': _clock().toUtc().toIso8601String(),
        },
        applyLocal: () async {
          await (db.update(db.transactions)
                ..where((t) =>
                    t.captureId.equals(captureId) &
                    t.status.equals('void').not()))
              .write(const TransactionsCompanion(status: Value('void')));
          await (db.update(db.captures)..where((t) => t.id.equals(captureId)))
              .write(const CapturesCompanion(status: Value('undone')));
        },
      );
      return const Right(null);
    } on SubscriptionInactiveException {
      return Left(SubscriptionInactiveException.failure);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  /// A call that needs internet, answered as `Either`.
  Future<Either<Failure, void>> _online(Future<void> Function() call) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await call();
      return const Right(null);
    } on ServerException catch (e) {
      // the operator switched reading off: hide it now, without waiting for the next sync to say so
      if (e.errorModel.code == 'CAPTURE_DISABLED') {
        await state.write(SyncStateStore.captureEnabledKey, 'false');
      }
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  /// Keeps the page the server answered, without waiting for the next pull.
  Future<void> _storePage(Map<String, dynamic> capture) => applier.apply({
        'captures': [
          {
            'id': capture['id'],
            'deleted': false,
            'syncVersion': 0,
            'businessDate': capture['businessDate'],
            'takenAt': capture['takenAt'],
            'status': capture['status'],
            'pageKind': capture['pageKind'],
            'errorCode': capture['errorCode'],
            'hasResult': capture['status'] == 'ready' ||
                capture['status'] == 'committed',
            'imageDeleted': capture['imageDeleted'],
            'committedAt': capture['committedAt'],
          },
        ],
      });

  TransactionsCompanion _transactionRow(Map<String, dynamic> t) =>
      TransactionsCompanion.insert(
        id: t['id'] as String,
        businessDate: t['businessDate'] as String,
        recordedAt: t['recordedAt'] as String,
        contactId: Value(t['contactId'] as String?),
        counterpartyName: Value(t['counterpartyName'] as String?),
        counterpartyPhone: Value(t['counterpartyPhone'] as String?),
        amount: t['amount'] as int,
        currency: t['currency'] as String,
        channelId: Value(t['channelId'] as String?),
        status: t['status'] as String,
        note: Value(t['note'] as String?),
        entryKind: Value(t['entryKind'] as String? ?? 'payment'),
        source: const Value('capture'),
        captureId: Value(t['captureId'] as String?),
        captureRowIndex: Value(t['captureRowIndex'] as int?),
      );
}
