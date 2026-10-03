import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';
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

CaptureCubit cubitOn(FakeRepository repo) => CaptureCubit(
      scanPageUseCase: ScanPageUseCase(repository: repo),
      checkPageUseCase: CheckPageUseCase(repository: repo),
      preparePageUseCase: PreparePageUseCase(repository: repo),
    );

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
      ..scanned = Left(Failure(errMessage: 'permission_denied'));
    final cubit = cubitOn(repo);
    await cubit.capture();
    final state = cubit.state as CaptureFailureState;
    expect(state.errMessage, 'permission_denied');
    expect(repo.calls, ['scan:camera']);
  });

  test('a check failure and a prepare failure end in a failure state',
      () async {
    final failingCheck = FakeRepository()
      ..checked = Left(Failure(errMessage: 'boom'));
    final a = cubitOn(failingCheck);
    await a.capture();
    expect(a.state, isA<CaptureFailureState>());

    final failingPrepare = FakeRepository()
      ..prepared = Left(Failure(errMessage: 'image_too_large'));
    final b = cubitOn(failingPrepare);
    await b.capture();
    expect((b.state as CaptureFailureState).errMessage, 'image_too_large');
  });
}
