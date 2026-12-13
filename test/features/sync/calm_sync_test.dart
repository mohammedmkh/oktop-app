import 'package:oktop_app/features/sync/presentation/cubit/sync_state.dart';
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/pruner.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_now_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_sync_progress_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';

class _Net implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

class _Api implements ApiConsumer {
  Map<String, dynamic> bootstrap = {};
  Map<String, dynamic> pull = {};

  @override
  Future get(String path,
      {Object? data, Map<String, dynamic>? queryParameters}) async {
    return path.endsWith('bootstrap') ? bootstrap : pull;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Repo extends SyncRepository {
  int syncs = 0;
  final waiting = StreamController<int>();
  @override
  Future<Either<Failure, void>> sync() async {
    syncs++;
    return const Right(null);
  }

  @override
  Stream<bool> watchCaptureEnabled() => Stream.value(true);

  @override
  Stream<SyncProgress?> watchProgress() => const Stream.empty();
  @override
  Stream<int> watchPending() => waiting.stream;
  @override
  Stream<SubscriptionAccess> watchAccess() => const Stream.empty();
  @override
  Future<int> pendingCount() async => 0;
  @override
  Future<List<RejectedFact>> rejectedFacts() async => [];
  @override
  Future<DateTime?> lastSyncAt() async => null;
}

class _Connectivity extends Fake implements Connectivity {
  final changes = StreamController<List<ConnectivityResult>>();
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

void main() {
  group('what every answer carries: cash, the reading switch, the pace', () {
    late AppDatabase db;
    late _Api api;
    late SyncStateStore state;
    late SyncRepositoryImpl repo;

    setUp(() {
      db = AppDatabase.inMemory();
      api = _Api();
      state = SyncStateStore(db);
      repo = SyncRepositoryImpl(
        networkInfo: _Net(),
        remote: SyncRemoteDataSource(api),
        applier: ChangesApplier(db),
        state: state,
        outbox: OutboxStore(db),
        pruner: Pruner(db, state),
        clock: () => DateTime.utc(2026, 10, 3),
      );
      api.bootstrap = {
        'tenant': {'id': 'tn1', 'name': 'x', 'currency': 'ILS'},
        'settings': {},
        'currencies': [
          {'code': 'ILS', 'exponent': 2}
        ],
        'cash': [
          {
            'currency': 'ILS',
            'exponent': 2,
            'opening': 100,
            'income': 50,
            'repayments': 0,
            'expenses': 20,
            'balance': 130
          }
        ],
        'captureEnabled': true,
        'pacing': {'delaySeconds': 30, 'jitterSeconds': 15},
        'entitlements': {'features': {}, 'limits': {}, 'usage': {}},
        'localWindowDays': 60,
        'changes': <String, dynamic>{},
        'cursor': 1,
      };
      api.pull = {
        'changes': <String, dynamic>{},
        'currencies': [
          {'code': 'ILS', 'exponent': 2}
        ],
        'cash': [],
        'captureEnabled': true,
        'pacing': {'delaySeconds': 30, 'jitterSeconds': 15},
        'nextCursor': 1,
        'hasMore': false,
      };
    });
    tearDown(() => db.close());

    test('the first snapshot keeps the cash, reading is on, the pace is stored',
        () async {
      expect((await repo.sync()).isRight(), isTrue);
      final cash = await state.readJson(SyncStateStore.cashKey) as List;
      expect((cash.single as Map)['balance'], 130);
      expect(await state.captureEnabled, isTrue);
      expect(await state.pacing, (delay: 30, jitter: 15));
    });

    test('a later pull can switch reading off and change the pace', () async {
      await repo.sync();
      api.pull = {
        ...api.pull,
        'captureEnabled': false,
        'pacing': {'delaySeconds': 90, 'jitterSeconds': 0},
      };
      await repo.sync();
      expect(await state.captureEnabled, isFalse);
      expect(await state.pacing, (delay: 90, jitter: 0));
      expect(await repo.watchCaptureEnabled().first, isFalse);

      // and on again
      api.pull = {...api.pull, 'captureEnabled': true};
      await repo.sync();
      expect(await state.captureEnabled, isTrue);
    });

    test(
        'a phone that has not synced yet hides reading and uses a default pace',
        () async {
      // photo reading is a service the operator switches on (Z224)
      expect(await state.captureEnabled, isFalse);
      expect(await state.pacing, (delay: 30, jitter: 15));
    });
  });

  group('calm sync', () {
    late _Repo repo;
    late SyncCubit cubit;

    SyncCubit make(Duration wait) => SyncCubit(
          syncNowUseCase: SyncNowUseCase(repository: repo),
          syncInfoUseCase: SyncInfoUseCase(repository: repo),
          watchSyncProgressUseCase: WatchSyncProgressUseCase(repository: repo),
          connectivity: _Connectivity(),
          pacing: () async => wait,
        );

    setUp(() => repo = _Repo());
    tearDown(() => cubit.close());

    test('three saves in a row become one sync after the wait', () async {
      cubit = make(const Duration(milliseconds: 60));
      await cubit.syncSoon();
      await cubit.syncSoon();
      await cubit.syncSoon();
      expect(repo.syncs, 0); // nothing yet: the wait has not passed
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(repo.syncs, 1);
    });

    test('the manual sync is immediate', () async {
      cubit = make(const Duration(seconds: 30));
      await cubit.sync();
      expect(repo.syncs, 1);
    });

    test('a new save after the sync waits again', () async {
      cubit = make(const Duration(milliseconds: 30));
      await cubit.syncSoon();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await cubit.syncSoon();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(repo.syncs, 2);
    });

    test('no pace given: it syncs at once', () async {
      cubit = SyncCubit(
        syncNowUseCase: SyncNowUseCase(repository: repo),
        syncInfoUseCase: SyncInfoUseCase(repository: repo),
        watchSyncProgressUseCase: WatchSyncProgressUseCase(repository: repo),
        connectivity: _Connectivity(),
      );
      await cubit.syncSoon();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.syncs, 1);
    });

    test('losing the network and a new entry show at once, not after a sync',
        () async {
      final network = _Connectivity();
      cubit = SyncCubit(
        syncNowUseCase: SyncNowUseCase(repository: repo),
        syncInfoUseCase: SyncInfoUseCase(repository: repo),
        watchSyncProgressUseCase: WatchSyncProgressUseCase(repository: repo),
        connectivity: network,
      );
      await cubit.start();
      network.changes.add([ConnectivityResult.none]);
      repo.waiting.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.phase, SyncPhase.offline);
      expect(cubit.state.pending, 1);
    });

    test('closing the app cancels a waiting sync', () async {
      cubit = make(const Duration(milliseconds: 60));
      await cubit.syncSoon();
      cubit.stop();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(repo.syncs, 0);
    });
  });
}
