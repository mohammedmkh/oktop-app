import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_remote_data_source.dart';
import 'package:oktop_app/features/capture/data/repositories/capture_pages_repository_impl.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/entries_limit.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _Network implements NetworkInfo {
  bool online = false;

  @override
  Future<bool> get isConnected async => online;
}

class _Api implements ApiConsumer {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Remote extends CaptureRemoteDataSource {
  _Remote() : super(_Api());

  final sent = <String>[];

  @override
  Future<Map<String, dynamic>> upload({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  }) async {
    sent.add(id);
    return {
      'capture': {
        'id': id,
        'businessDate': businessDate,
        'takenAt': takenAt.toUtc().toIso8601String(),
        'status': 'queued',
      },
    };
  }
}

void main() {
  test('a page taken offline waits on the phone and is sent once online',
      () async {
    final db = AppDatabase.inMemory();
    final dir = await Directory.systemTemp.createTemp('pages');
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final state = SyncStateStore(db);
    final network = _Network();
    final remote = _Remote();
    final repo = CapturePagesRepositoryImpl(
      networkInfo: network,
      remote: remote,
      db: db,
      outbox: OutboxStore(db, nowMs: () => 1, readOnly: () async => false),
      applier: ChangesApplier(db),
      state: state,
      limit: EntriesLimit(db, state),
      pagesDir: () async => Directory('${dir.path}/kept'),
    );
    final photo = File('${dir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);

    final sent = await repo.send(
        id: 'p1',
        path: photo.path,
        businessDate: '2026-12-13',
        takenAt: DateTime(2026, 12, 13));
    expect(sent.getOrElse(() => true), isFalse);
    expect((await repo.watchPages().first).single.status.name, 'waiting');

    network.online = true;
    await repo.sendWaiting();

    expect(remote.sent, ['p1']);
    expect((await repo.watchPages().first).single.status.name, 'queued');
    expect(File('${dir.path}/kept/p1.jpg').existsSync(), isFalse);
  });
}
