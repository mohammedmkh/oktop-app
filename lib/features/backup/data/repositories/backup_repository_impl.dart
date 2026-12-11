import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/backup/domain/logic/backup_file.dart';
import 'package:oktop_app/features/backup/domain/repositories/backup_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class BackupRepositoryImpl extends BackupRepository {
  BackupRepositoryImpl({required this.db, required this.state});

  final AppDatabase db;
  final SyncStateStore state;

  @override
  Future<Either<Failure, String>> exportBackup() async {
    try {
      final now = DateTime.now();
      final contacts = await db.select(db.contacts).get();
      final transactions = await db.select(db.transactions).get();
      final unsent = await db.select(db.outbox).get();
      final doc = BackupFile.build(
        exportedAt: now,
        business: await state.readJson(SyncStateStore.tenantKey),
        contacts: [for (final r in contacts) r.toJson()],
        transactions: [for (final r in transactions) r.toJson()],
        unsent: [
          for (final r in unsent)
            {
              'kind': r.kind,
              'payload': r.payload,
              'state': r.state,
              'createdAtMs': r.createdAtMs,
            }
        ],
      );
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, BackupFile.fileName(now)));
      await file.writeAsString(jsonEncode(doc));
      return Right(file.path);
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }
}
