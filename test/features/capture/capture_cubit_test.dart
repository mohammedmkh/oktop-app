import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/capture/domain/usecases/check_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/prepare_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/scan_page_usecase.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';

/// A repository whose answers the test sets.
class FakeRepository extends CaptureRepository {
  Either<Failure, String?> scanned = const Right('/scan.jpg');
  Either<Failure, PageCheck> checked = const Right(PageCheck([]));
  Either<Failure, PreparedPage> prepared = const Right(
    PreparedPage(
        path: '/ready.jpg', sizeBytes: 120000, width: 1155, height: 1600),
  );
  final calls = <String>[];

  @override
  Future<Either<Failure, String?>> scanPage({required bool fromGallery}) async {
    calls.add(fromGallery ? 'scan:gallery' : 'scan:camera');
    return scanned;
  }

  @override
  Future<Either<Failure, PageCheck>> checkPage(String path) async {
    calls.add('check');
    return checked;
  }

  @override
  Future<Either<Failure, PreparedPage>> preparePage(String path) async {
    calls.add('prepare');
    return prepared;
  }
}

/// The server side of pages: only the upload matters to the capture screen.
class FakePages implements CapturePagesRepository {
  Either<Failure, void> uploadResult = const Right(null);
  final uploads = <Map<String, Object?>>[];

  @override
  Future<Either<Failure, void>> upload({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  }) async {
    uploads.add({'id': id, 'path': path, 'date': businessDate});
    return uploadResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

CaptureCubit cubitOn(FakeRepository repo, [FakePages? pages]) {
  var n = 0;
  return CaptureCubit(
    scanPageUseCase: ScanPageUseCase(repository: repo),
    checkPageUseCase: CheckPageUseCase(repository: repo),
    preparePageUseCase: PreparePageUseCase(repository: repo),
    uploadPageUseCase: UploadPageUseCase(repository: pages ?? FakePages()),
    newId: () => 'page-${++n}',
  );
}

Future<List<Type>> run(
    CaptureCubit cubit, Future<void> Function() action) async {
  final seen = <Type>[];
  final sub = cubit.stream.listen((s) => seen.add(s.runtimeType));
  await action();
  await Future<void>.delayed(Duration.zero);
  await sub.cancel();
  return seen;
}

void main() {
  test('a clear page goes straight to ready, and only then', () async {
    final repo = FakeRepository();
    final cubit = cubitOn(repo);
    final seen = await run(cubit, cubit.capture);
    expect(seen, [
      CaptureScanningState,
      CaptureCheckingState,
      CapturePreparingState,
      CaptureReadyState,
    ]);
    expect(repo.calls, ['scan:camera', 'check', 'prepare']);
  });

  test('a page the phone doubts waits for the user: nothing is prepared yet',
      () async {
    final repo = FakeRepository()
      ..checked = const Right(PageCheck([PageDoubt.maybeNotAPage]));
    final cubit = cubitOn(repo);
    final seen = await run(cubit, cubit.capture);
    expect(seen.last, CaptureNeedsDecisionState);
    expect(repo.calls, ['scan:camera', 'check']);
  });

  test('"use anyway" prepares the page the phone doubted', () async {
    final repo = FakeRepository()
      ..checked = const Right(PageCheck([PageDoubt.notAPage]));
    final cubit = cubitOn(repo);
    await cubit.capture();
    final seen = await run(cubit, cubit.useAnyway);
    expect(seen, [CapturePreparingState, CaptureReadyState]);
    expect(repo.calls.last, 'prepare');
  });

  test('"use anyway" with nothing waiting does nothing', () async {
    final repo = FakeRepository();
    final cubit = cubitOn(repo);
    await cubit.useAnyway();
    expect(repo.calls, isEmpty);
    expect(cubit.state, isA<CaptureInitial>());
  });

  test('the user cancelling the camera returns to the start without checking',
      () async {
    final repo = FakeRepository()..scanned = const Right(null);
    final cubit = cubitOn(repo);
    final seen = await run(cubit, cubit.capture);
    expect(seen, [CaptureScanningState, CaptureInitial]);
    expect(repo.calls, ['scan:camera']);
  });

  test('the gallery is asked for when chosen', () async {
    final repo = FakeRepository();
    await cubitOn(repo).capture(fromGallery: true);
    expect(repo.calls.first, 'scan:gallery');
  });

  test(
      'a scanner failure (permission) is reported with its code, and nothing else runs',
      () async {
    final repo = FakeRepository()
      ..scanned = Left(Failure(code: 'permission_denied'));
    final cubit = cubitOn(repo);
    await cubit.capture();
    final state = cubit.state as CaptureFailureState;
    expect(state.code, 'permission_denied');
    expect(repo.calls, ['scan:camera']);
  });

  test('a check failure and a prepare failure end in a failure state',
      () async {
    final failingCheck = FakeRepository()
      ..checked = Left(Failure(code: 'boom'));
    final a = cubitOn(failingCheck);
    await a.capture();
    expect(a.state, isA<CaptureFailureState>());

    final failingPrepare = FakeRepository()
      ..prepared = Left(Failure(code: 'image_too_large'));
    final b = cubitOn(failingPrepare);
    await b.capture();
    expect((b.state as CaptureFailureState).code, 'image_too_large');
  });

  group('upload', () {
    test('a ready page is uploaded with its own id and the chosen date',
        () async {
      final repo = FakeRepository();
      final pages = FakePages();
      final cubit = cubitOn(repo, pages);
      await cubit.capture();
      await cubit.upload(businessDate: '2026-10-01');
      expect(cubit.state, isA<CaptureUploadedState>());
      expect(pages.uploads.single,
          {'id': 'page-1', 'path': '/ready.jpg', 'date': '2026-10-01'});
    });

    test('a failed upload keeps the page, and the retry sends the SAME id',
        () async {
      final repo = FakeRepository();
      final pages = FakePages()
        ..uploadResult = Left(Failure(code: 'NETWORK_ERROR'));
      final cubit = cubitOn(repo, pages);
      await cubit.capture();
      await cubit.upload(businessDate: '2026-10-01');
      expect(cubit.state, isA<CaptureUploadFailedState>());
      expect((cubit.state as CaptureUploadFailedState).code, 'NETWORK_ERROR');

      pages.uploadResult = const Right(null);
      await cubit.upload(businessDate: '2026-10-01');
      expect(cubit.state, isA<CaptureUploadedState>());
      expect(pages.uploads.map((u) => u['id']), ['page-1', 'page-1']);
    });

    test('a new page gets a new id', () async {
      final repo = FakeRepository();
      final pages = FakePages();
      final cubit = cubitOn(repo, pages);
      await cubit.capture();
      await cubit.upload(businessDate: '2026-10-01');
      await cubit.capture();
      await cubit.upload(businessDate: '2026-10-02');
      expect(pages.uploads.map((u) => u['id']), ['page-1', 'page-2']);
    });

    test('nothing is uploaded before a page is ready', () async {
      final pages = FakePages();
      final cubit = cubitOn(FakeRepository(), pages);
      await cubit.upload(businessDate: '2026-10-01');
      expect(pages.uploads, isEmpty);
    });
  });
}
