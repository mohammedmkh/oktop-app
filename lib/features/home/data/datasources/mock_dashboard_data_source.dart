import 'package:oktop_app/features/home/domain/entities/dashboard_summary.dart';

/// TEMPORARY: fixed numbers so the home screen has its final shape. Replace with a source that reads the local
/// database (today's entries, unconfirmed ones, the sum of the customers' balances) in the dashboard task.
class MockDashboardDataSource {
  Future<DashboardSummary> summary() async => const DashboardSummary(
        todayTotal: 125050,
        todayCount: 8,
        unconfirmedCount: 3,
        debtsTotal: 480000,
        currency: 'ILS',
        exponent: 2,
      );
}
