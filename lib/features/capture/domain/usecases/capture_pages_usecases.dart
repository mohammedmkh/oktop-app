import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_page.dart';
import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';
import 'package:oktop_app/features/capture/domain/entities/review_row.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_pages_repository.dart';

class UploadPageUseCase {
  UploadPageUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<Either<Failure, void>> call({
    required String id,
    required String path,
    required String businessDate,
    required DateTime takenAt,
  }) =>
      repository.upload(
          id: id, path: path, businessDate: businessDate, takenAt: takenAt);
}

class WatchPagesUseCase {
  WatchPagesUseCase({required this.repository});

  final CapturePagesRepository repository;

  Stream<List<CapturePage>> call() => repository.watchPages();
}

class LoadResultUseCase {
  LoadResultUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<Either<Failure, CaptureResult>> call(String id) =>
      repository.loadResult(id);
}

class RetryPageUseCase {
  RetryPageUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<Either<Failure, void>> call(String id) => repository.retry(id);
}

class GetReviewContextUseCase {
  GetReviewContextUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<ReviewContext> call() => repository.reviewContext();
}

class SavePageUseCase {
  SavePageUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<Either<Failure, void>> call(
          {required String captureId, required List<ReviewRow> rows}) =>
      repository.save(captureId: captureId, rows: rows);
}

class UndoPageUseCase {
  UndoPageUseCase({required this.repository});

  final CapturePagesRepository repository;

  Future<Either<Failure, void>> call(String captureId) =>
      repository.undo(captureId);
}
