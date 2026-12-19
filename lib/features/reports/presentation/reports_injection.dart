import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';

void initReportsDependencies() {
  // Cubit: the figures come from the entries and the people already on the phone
  getIt.registerFactory(() => ReportsCubit(
        watchEntriesUseCase: getIt(),
        watchCustomersUseCase: getIt(),
        watchCashUseCase: getIt(),
        watchDeletedUseCase: getIt(),
        watchPersonalUseCase: getIt(),
      ));
}
