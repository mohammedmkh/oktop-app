import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  LogoutUseCase({required this.repository});

  final AuthRepository repository;

  Future<Either<Failure, void>> call({bool erase = false}) =>
      repository.logout(erase: erase);
}
