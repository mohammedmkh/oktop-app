import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_file.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_sheets.dart';
import 'package:oktop_app/features/backup/domain/logic/xlsx_file.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/data/datasources/unreflected_entries.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BackupRepositoryImpl extends BackupRepository {
  BackupRepositoryImpl(
      {required this.db,
      required this.state,
      required this.api,
      required this.networkInfo});

  final AppDatabase db;
  final SyncStateStore state;
  final ApiConsumer api;
  final NetworkInfo networkInfo;

  /// The most the server gives in one page.
  static const pageSize = 1000;

  /// Every entry on the server, oldest first: one added while reading lands at the end and shifts no page.
  Future<List<Map<String, dynamic>>> _serverEntries(
      void Function(int done, int total)? onProgress,
      bool Function()? cancelled) async {
    final rows = <Map<String, dynamic>>[];
    for (var page = 1;; page++) {
      final answer = await api.get(EndPoints.transactions, queryParameters: {
        'page': page,
        'pageSize': pageSize,
        'sort': 'businessDate',
      }) as Map;
      if (cancelled?.call() ?? false) return rows;
      final data = (answer['data'] as List).cast<Map<String, dynamic>>();
      rows.addAll(data);
      final total = ((answer['meta'] as Map?)?['total'] as num?)?.toInt() ?? 0;
      onProgress?.call(rows.length, total);
      if (data.isEmpty || rows.length >= total) return rows;
    }
  }

  @override
  Future<Either<Failure, BackupResult>> exportBackup({
    BackupFormat format = BackupFormat.excel,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) async {
    try {
      // the phone is enough when it holds everything; otherwise the server fills in the rest if it answers
      var complete = await state.hasFullHistory;
      var server = <Map<String, dynamic>>[];
      if (!complete && await networkInfo.isConnected) {
        try {
          server = await _serverEntries(onProgress, cancelled);
          complete = true;
        } catch (_) {
          // no answer is not a failure: the copy is made from the phone
          server = [];
        }
      }
      if (cancelled?.call() ?? false) return Left(Failure(code: 'CANCELLED'));
      final now = DateTime.now();
      final contacts = await db.select(db.contacts).get();
      final phone = await db.select(db.transactions).get();
      final unsent = await db.select(db.outbox).get();
      final entries =
          BackupFile.merge(server, [for (final r in phone) r.toJson()]);
      final List<int> bytes;
      if (format == BackupFormat.excel) {
        bytes = XlsxFile.build(await _sheets(contacts, entries));
      } else {
        bytes = utf8.encode(jsonEncode(BackupFile.build(
          exportedAt: now,
          business: await state.readJson(SyncStateStore.tenantKey),
          contacts: [for (final r in contacts) r.toJson()],
          transactions: entries,
          unsent: [
            for (final r in unsent)
              {
                'kind': r.kind,
                'payload': r.payload,
                'state': r.state,
                'createdAtMs': r.createdAtMs,
              }
          ],
          complete: complete,
        )));
      }
      final dir = await getTemporaryDirectory();
      final excel = format == BackupFormat.excel;
      final file = File(p.join(dir.path,
          BackupFile.fileName(now, extension: excel ? 'xlsx' : 'json')));
      await file.writeAsBytes(bytes);
      String? since;
      for (final e in entries) {
        final day = e['businessDate'] as String?;
        if (day != null && (since == null || day.compareTo(since) < 0)) {
          since = day;
        }
      }
      return Right(BackupResult(
          path: file.path,
          people: contacts.length,
          entries: entries.length,
          complete: complete,
          since: since,
          mime: excel
              ? 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
              : 'application/json'));
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  /// The balances as the app shows them: the server's, with what it does not know yet.
  Future<List<XlsxSheet>> _sheets(
      List<ContactRow> contacts, List<Map<String, dynamic>> entries) async {
    final unreflected = UnreflectedEntries(db);
    final pending = <String, Map<String, int>>{};
    void add(EntrySnapshot? e, int sign) {
      final contact = e?.contactId;
      if (e == null || contact == null) return;
      if (e.kind != 'debt' && e.kind != 'repayment') return;
      final sums = pending.putIfAbsent(contact, () => {});
      sums[e.currency] = (sums[e.currency] ?? 0) +
          sign * (e.kind == 'debt' ? e.amount : -e.amount);
    }

    for (final c in await unreflected.changes()) {
      add(c.before, -1);
      add(c.now, 1);
    }
    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    return BackupSheets.build(
      people: [
        for (final c in contacts)
          (
            id: c.id,
            name: c.name,
            phone: c.phone ?? '',
            trader: c.kind == 'trader',
            balances: {
              for (final code in {
                ...c.balances.keys,
                ...?pending[c.id]?.keys
              })
                code: (c.balances[code] ?? 0) + (pending[c.id]?[code] ?? 0)
            },
          )
      ],
      entries: entries,
      exponents: {
        if (currencies is List)
          for (final x in currencies.cast<Map<String, dynamic>>())
            x['code'] as String: (x['exponent'] as num).toInt(),
      },
      refused: await unreflected.refusedIds(),
    );
  }
}
