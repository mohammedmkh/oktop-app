import 'package:oktop_app/features/home/domain/entities/historical_period_entity.dart';
import 'package:oktop_app/features/home/domain/usecases/get_historical_periods_usecase.dart';
import 'package:oktop_app/features/home/presentation/cubit/home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetHistoricalPeriodsUseCase getHistoricalPeriodsUseCase;

  HomeCubit({required this.getHistoricalPeriodsUseCase}) : super(HomeInitial());

  List<HistoricalPeriodEntity> historicalPeriods = [];

  Future<void> getHistoricalPeriods() async {
    emit(GetHistoricalPeriodsLoading());

    final result = await getHistoricalPeriodsUseCase();

    result.fold(
      (failure) =>
          emit(GetHistoricalPeriodsFailure(errMessage: failure.errMessage)),
      (periods) {
        historicalPeriods = periods;
        emit(GetHistoricalPeriodsSuccess());
      },
    );
  }
}
