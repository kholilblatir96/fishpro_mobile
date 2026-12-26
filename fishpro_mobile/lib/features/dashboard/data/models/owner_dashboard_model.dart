/// Models matching `GET /api/dashboard/owner/` from `fco-b`.
class OwnerDashboardData {
  const OwnerDashboardData({
    required this.ownerName,
    required this.kpi,
    required this.fleet,
    required this.recentLandings,
  });

  final String ownerName;
  final OwnerKpi kpi;
  final List<FleetShipItem> fleet;
  final List<OwnerLandingItem> recentLandings;

  factory OwnerDashboardData.fromJson(Map<String, dynamic> json) {
    final ownerMap = json['owner'] as Map<String, dynamic>? ?? const {};
    final kpiMap = json['kpi'] as Map<String, dynamic>? ?? const {};
    final fleetList = json['fleet'] as List<dynamic>? ?? const [];
    final landingsList = json['recent_landings'] as List<dynamic>? ?? const [];

    return OwnerDashboardData(
      ownerName: ownerMap['name'] as String? ?? 'Pemilik Kapal',
      kpi: OwnerKpi.fromJson(kpiMap),
      fleet: fleetList
          .whereType<Map<String, dynamic>>()
          .map(FleetShipItem.fromJson)
          .toList(),
      recentLandings: landingsList
          .whereType<Map<String, dynamic>>()
          .map(OwnerLandingItem.fromJson)
          .toList(),
    );
  }
}

class OwnerKpi {
  const OwnerKpi({
    required this.shipsCount,
    required this.activeShipsCount,
    required this.unassignedCaptainsCount,
    required this.catchesCount,
    required this.totalVolumeKg,
    required this.totalPnbp,
    required this.averageQuotaPct,
    required this.quotaRadar,
  });

  final int shipsCount;
  final int activeShipsCount;
  final int unassignedCaptainsCount;
  final int catchesCount;
  final double totalVolumeKg;
  final double totalPnbp;
  final int averageQuotaPct;
  final QuotaRadar quotaRadar;

  factory OwnerKpi.fromJson(Map<String, dynamic> json) {
    return OwnerKpi(
      shipsCount: (json['ships_count'] as num?)?.toInt() ?? 0,
      activeShipsCount: (json['active_ships_count'] as num?)?.toInt() ?? 0,
      unassignedCaptainsCount:
          (json['unassigned_captains_count'] as num?)?.toInt() ?? 0,
      catchesCount: (json['catches_count'] as num?)?.toInt() ?? 0,
      totalVolumeKg: (json['total_volume_kg'] as num?)?.toDouble() ?? 0,
      totalPnbp: (json['total_pnbp'] as num?)?.toDouble() ?? 0,
      averageQuotaPct: (json['average_quota_pct'] as num?)?.toInt() ?? 0,
      quotaRadar: QuotaRadar.fromJson(
        json['quota_radar'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class QuotaRadar {
  const QuotaRadar({
    required this.safe,
    required this.warning,
    required this.critical,
  });

  final int safe;
  final int warning;
  final int critical;

  factory QuotaRadar.fromJson(Map<String, dynamic> json) {
    return QuotaRadar(
      safe: (json['safe'] as num?)?.toInt() ?? 0,
      warning: (json['warning'] as num?)?.toInt() ?? 0,
      critical: (json['critical'] as num?)?.toInt() ?? 0,
    );
  }
}

class FleetShipItem {
  const FleetShipItem({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.captainName,
    required this.active,
    required this.hasQuota,
    this.quotaPercentage,
    this.remainingQuotaKg,
    this.totalQuotaKg,
  });

  final int id;
  final String name;
  final String registrationNumber;
  final String? captainName;
  final bool active;
  final bool hasQuota;
  final int? quotaPercentage;
  final double? remainingQuotaKg;
  final double? totalQuotaKg;

  factory FleetShipItem.fromJson(Map<String, dynamic> json) {
    return FleetShipItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Kapal',
      registrationNumber: json['registration_number'] as String? ?? '-',
      captainName: json['captain_name'] as String?,
      active: json['active'] as bool? ?? false,
      hasQuota: json['has_quota'] as bool? ?? false,
      quotaPercentage: (json['quota_percentage'] as num?)?.toInt(),
      remainingQuotaKg: (json['remaining_quota_kg'] as num?)?.toDouble(),
      totalQuotaKg: (json['total_quota_kg'] as num?)?.toDouble(),
    );
  }
}

class OwnerLandingItem {
  const OwnerLandingItem({
    required this.shipName,
    required this.shipReg,
    required this.date,
    required this.species,
    required this.quantity,
    required this.unit,
    required this.pnbp,
    required this.sealStatus,
  });

  final String shipName;
  final String shipReg;
  final String date;
  final String species;
  final double quantity;
  final String unit;
  final double pnbp;
  final String sealStatus;

  factory OwnerLandingItem.fromJson(Map<String, dynamic> json) {
    return OwnerLandingItem(
      shipName: json['ship_name'] as String? ?? 'Kapal',
      shipReg: json['ship_reg'] as String? ?? '',
      date: json['date'] as String? ?? '',
      species: json['species'] as String? ?? 'Ikan',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      pnbp: (json['pnbp'] as num?)?.toDouble() ?? 0,
      sealStatus: json['seal_status'] as String? ?? 'Terverifikasi',
    );
  }
}
