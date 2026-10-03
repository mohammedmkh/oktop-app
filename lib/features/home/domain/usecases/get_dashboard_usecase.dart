import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';
import 'package:oktop_app/features/home/domain/repositories/dashboard_repository.dart';

class GetDashboardUseCase {
  GetDashboardUseCase({required this.repository});

  final DashboardRepository repository;

  Future<DashboardSummary> call() => repository.summary();
}
