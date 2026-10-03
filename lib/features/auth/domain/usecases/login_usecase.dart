import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  LoginUseCase({required this.repository});

  final AuthRepository repository;

  Future<Either<Failure, void>> call(
          {required String email, required String password}) =>
      repository.login(email: email.trim(), password: password);
}
