import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';

class ScanPageUseCase {
  ScanPageUseCase({required this.repository});

  final CaptureRepository repository;

  Future<Either<Failure, String?>> call({required bool fromGallery}) =>
      repository.scanPage(fromGallery: fromGallery);
}
