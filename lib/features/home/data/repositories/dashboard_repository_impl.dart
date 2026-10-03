import 'package:oktop_app/features/home/data/datasources/mock_dashboard_data_source.dart';
import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';
import 'package:oktop_app/features/home/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl extends DashboardRepository {
  DashboardRepositoryImpl({required this.source});

  final MockDashboardDataSource source;

  @override
  Future<DashboardSummary> summary() => source.summary();
}
