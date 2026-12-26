import '../../../../core/network/api_client.dart';
import 'models/captain_dashboard_model.dart';
import 'models/catch_history_model.dart';
import 'models/owner_dashboard_model.dart';

/// Additional ship specifications fetched from `GET /api/ships/ships/{id}/`.
class ShipDetailExtra {
  const ShipDetailExtra({
    this.grossTonnage,
    this.length,
    this.width,
    this.yearBuilt,
    this.homePort,
    this.ownerName,
    this.captainName,
  });

  final double? grossTonnage;
  final double? length;
  final double? width;
  final int? yearBuilt;
  final String? homePort;
  final String? ownerName;
  final String? captainName;

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  factory ShipDetailExtra.fromJson(Map<String, dynamic> json) {
    return ShipDetailExtra(
      grossTonnage: _toDouble(json['gross_tonnage']),
      length: _toDouble(json['length']),
      width: _toDouble(json['width']),
      yearBuilt: _toInt(json['year_built']),
      homePort: json['home_port'] as String?,
      ownerName: json['owner_name'] as String?,
      captainName: json['captain_name'] as String?,
    );
  }
}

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

  /// Fetches full ship specifications (GT, dimensions, year built, home port).
  /// Returns `null` if unavailable so summary views remain resilient.
  Future<ShipDetailExtra?> fetchShipDetail(int shipId) async {
    try {
      final json = await _apiClient.getMap('/ships/ships/$shipId/');
      return ShipDetailExtra.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Fetches paginated catch history from `GET /api/catches/fish-catches/`.
  /// Returns `null` when unavailable so callers can keep dashboard summaries.
  Future<CatchHistoryPage?> fetchCatchHistoryPage({int page = 1}) async {
    try {
      final json = await _apiClient.getMap(
        '/catches/fish-catches/',
        queryParameters: {'page': page},
      );
      return CatchHistoryPage.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
