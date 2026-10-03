import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';
import 'package:oktop_app/features/home/domain/repositories/home_repository.dart';

class GetHistoricalPeriodsUseCase {
  final HomeRepository repository;

  GetHistoricalPeriodsUseCase({required this.repository});

  Future<Either<Failure, List<HistoricalPeriodEntity>>> call() {
    return repository.getHistoricalPeriods();
  }
}
