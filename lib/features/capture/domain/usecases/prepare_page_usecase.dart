import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';

class PreparePageUseCase {
  PreparePageUseCase({required this.repository});

  final CaptureRepository repository;

  Future<Either<Failure, PreparedPage>> call({required String path}) =>
      repository.preparePage(path);
}
