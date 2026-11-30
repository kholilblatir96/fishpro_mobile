import '../../../../core/network/api_client.dart';
import 'models/captain_dashboard_model.dart';
import 'models/owner_dashboard_model.dart';

/// Repository fetching role-specific dashboard summaries from `fco-b`.
class DashboardRepository {
  DashboardRepository({required this._apiClient});

  final ApiClient _apiClient;

  Future<OwnerDashboardData> fetchOwnerDashboard() async {
    final json = await _apiClient.getMap('/dashboard/owner/');
    return OwnerDashboardData.fromJson(json);
  }

  Future<CaptainDashboardData> fetchCaptainDashboard() async {
    final json = await _apiClient.getMap('/dashboard/captain/');
    return CaptainDashboardData.fromJson(json);
  }
}
