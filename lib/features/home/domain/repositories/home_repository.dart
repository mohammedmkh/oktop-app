import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';

abstract class HomeRepository {
  // جلب الفترات التاريخية مع حروب كل فترة
  Future<Either<Failure, List<HistoricalPeriodEntity>>> getHistoricalPeriods();
}
