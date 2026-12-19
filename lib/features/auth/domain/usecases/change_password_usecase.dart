import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';

class ChangePasswordUseCase {
  ChangePasswordUseCase({required this.repository});

  final AuthRepository repository;

  Future<Either<Failure, void>> call(
          {required String current, required String next}) =>
      repository.changePassword(current: current, next: next);
}
