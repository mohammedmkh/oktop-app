import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/home/data/datasources/home_remote_data_source.dart';
import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';
import 'package:oktop_app/features/home/domain/repositories/home_repository.dart';

class HomeRepositoryImpl extends HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  // Firestore يدير الـ offline cache بنفسه، لذلك لا نفحص NetworkInfo هنا.
  @override
  Future<Either<Failure, List<HistoricalPeriodEntity>>>
      getHistoricalPeriods() async {
    try {
      final periods = await remoteDataSource.getHistoricalPeriods();
      return Right(periods);
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }
}
