import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/domain/entities/user_entitiy.dart';

abstract class UserRepository {
  // جلب بيانات المستخدم
  Future<Either<Failure, UserEntity>> getUserData({required UserParams params});

  // تسجيل دخول مستخدم جديد أو حالي
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
      {required LoginParams params});

  // إنشاء حساب مستخدم جديد (Sign Up)
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
      {required SignupParams params});

  // استعادة كلمة المرور (Reset Password)
  Future<Either<Failure, void>> resetPassword(
      {required ResetPasswordParams params});
}
