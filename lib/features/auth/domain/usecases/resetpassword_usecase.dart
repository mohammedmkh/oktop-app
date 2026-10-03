import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/domain/repositories/user_repository.dart';

class ResetpasswordUseCase {
  final UserRepository repository;

  ResetpasswordUseCase({required this.repository});

  // قم بتغيير UserEntity إلى void لتتطابق مع الـ Repository
  Future<Either<Failure, void>> call({required ResetPasswordParams params}) {
    return repository.resetPassword(params: params);
  }
}
