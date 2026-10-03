import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';

abstract class DashboardRepository {
  Future<DashboardSummary> summary();
}
