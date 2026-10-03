import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';
import 'package:oktop_app/features/home/domain/usecases/get_dashboard_usecase.dart';

class DashboardState {}

final class DashboardLoadingState extends DashboardState {}

final class DashboardLoadedState extends DashboardState {
  final DashboardSummary summary;

  /// A debts ledger: the home offers adding a debt and recording a repayment.
  final bool debts;

  DashboardLoadedState({required this.summary, required this.debts});
}

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardUseCase getDashboardUseCase;
  final GetEntryFormContextUseCase getEntryFormContextUseCase;

  DashboardCubit({
    required this.getDashboardUseCase,
    required this.getEntryFormContextUseCase,
  }) : super(DashboardLoadingState());

  Future<void> load() async => emit(DashboardLoadedState(
        summary: await getDashboardUseCase(),
        debts: (await getEntryFormContextUseCase()).debts,
      ));
}
