import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class SyncNowUseCase {
  SyncNowUseCase({required this.repository});

  final SyncRepository repository;

  Future<Either<Failure, void>> call() => repository.sync();
}
