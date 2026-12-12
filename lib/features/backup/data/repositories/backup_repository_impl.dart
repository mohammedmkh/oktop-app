import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/entities/backup_result.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_file.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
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
    bool phoneOnly = false,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) async {
    if (!phoneOnly && !await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      final server = phoneOnly
          ? <Map<String, dynamic>>[]
          : await _serverEntries(onProgress, cancelled);
      if (cancelled?.call() ?? false) return Left(Failure(code: 'CANCELLED'));
      final now = DateTime.now();
      final contacts = await db.select(db.contacts).get();
      final phone = await db.select(db.transactions).get();
      final unsent = await db.select(db.outbox).get();
      final entries =
          BackupFile.merge(server, [for (final r in phone) r.toJson()]);
      final doc = BackupFile.build(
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
        complete: !phoneOnly,
      );
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, BackupFile.fileName(now)));
      await file.writeAsString(jsonEncode(doc));
      return Right(BackupResult(
          path: file.path,
          people: contacts.length,
          entries: entries.length,
          complete: !phoneOnly));
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }
}
