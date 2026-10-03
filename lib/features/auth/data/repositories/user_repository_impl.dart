import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/params/params.dart';
import 'package:oktop_app/features/auth/data/datasources/user_local_data_source.dart';
import 'package:oktop_app/features/auth/data/datasources/user_remote_data_source.dart';
import 'package:oktop_app/features/auth/domain/entities/user_entitiy.dart';
import 'package:oktop_app/features/auth/domain/repositories/user_repository.dart';

class UserRepositoryImpl extends UserRepository {
  final NetworkInfo networkInfo;
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, UserEntity>> getUserData({
    required UserParams params,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteUser = await remoteDataSource.getUser(params);
        await localDataSource.cacheUser(remoteUser);
        return Right(remoteUser);
      } on ServerException catch (e) {
        return Left(Failure(errMessage: e.errorModel.errorMessage));
      } catch (e) {
        // حارس لمنع أي استثناء غير متوقع من تعليق التطبيق
        return Left(Failure(errMessage: e.toString()));
      }
    } else {
      try {
        final localUser = await localDataSource.getLastUser();
        return Right(localUser);
      } on CacheExeption catch (e) {
        return Left(Failure(errMessage: e.errorMessage));
      } catch (e) {
        return Left(Failure(errMessage: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword({
    required LoginParams params,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        // 1. جلب البيانات من السيرفر
        final remoteUser = await remoteDataSource.login(params);

        await localDataSource.cacheUser(remoteUser);
        // 3. إرجاع النجاح مع الـ Entity
        return Right(remoteUser);
      } on ServerException catch (e) {
        return Left(Failure(errMessage: e.errorModel.errorMessage));
      } catch (e) {
        // الحارس العام لالتقاط أي خطأ فني أو نوع بيانات خاطئ (TypeError)
        return Left(Failure(errMessage: e.toString()));
      }
    } else {
      return Left(Failure(errMessage: "No internet connection"));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword({
    required SignupParams params,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        // 1. إرسال بيانات التسجيل للسيرفر
        final remoteUser = await remoteDataSource.signup(params);
        // 2. تخزين البيانات محلياً
        await localDataSource.cacheUser(remoteUser);
        // 3. إرجاع النجاح
        return Right(remoteUser);
      } on ServerException catch (e) {
        return Left(Failure(errMessage: e.errorModel.errorMessage));
      } catch (e) {
        return Left(Failure(errMessage: e.toString()));
      }
    } else {
      return Left(Failure(errMessage: "No internet connection"));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required ResetPasswordParams params,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        // تنفيذ طلب إعادة تعيين كلمة المرور
        await remoteDataSource.resetPassword(params);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(Failure(errMessage: e.errorModel.errorMessage));
      } catch (e) {
        return Left(Failure(errMessage: e.toString()));
      }
    } else {
      return Left(Failure(errMessage: "No internet connection"));
    }
  }
}
