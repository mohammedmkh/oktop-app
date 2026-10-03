import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';
import 'package:oktop_app/features/home/domain/usecases/get_dashboard_usecase.dart';

class DashboardState {}

final class DashboardLoadingState extends DashboardState {}

final class DashboardLoadedState extends DashboardState {
  final DashboardSummary summary;

  DashboardLoadedState({required this.summary});
}

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardUseCase getDashboardUseCase;

  DashboardCubit({required this.getDashboardUseCase})
      : super(DashboardLoadingState());

  Future<void> load() async =>
      emit(DashboardLoadedState(summary: await getDashboardUseCase()));
}
