import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/domain/entities/user_entitiy.dart';
import 'package:oktop_app/features/auth/domain/repositories/user_repository.dart';

class LogInUseCase {
  final UserRepository repository;

  LogInUseCase({required this.repository});

  Future<Either<Failure, UserEntity>> call({required LoginParams params}) {
    return repository.signInWithEmailAndPassword(params: params);
  }
}
