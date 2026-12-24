/// Models matching `GET /api/dashboard/captain/` from `fco-b`.
class CaptainDashboardData {
  const CaptainDashboardData({
    this.ship,
    this.quota,
    required this.catchesSummary,
    required this.recentCatches,
    required this.sealStatus,
  });

  final CaptainShipInfo? ship;
  final CaptainQuotaInfo? quota;
  final CaptainCatchesSummary catchesSummary;
  final List<CaptainCatchItem> recentCatches;
  final String sealStatus;

  factory CaptainDashboardData.fromJson(Map<String, dynamic> json) {
    final shipMap = json['ship'] as Map<String, dynamic>?;
    final quotaMap = json['quota'] as Map<String, dynamic>?;
    final summaryMap =
        json['catches_summary'] as Map<String, dynamic>? ?? const {};
    final recentList = json['recent_catches'] as List<dynamic>? ?? const [];
    final sealMap =
        json['seal_verification'] as Map<String, dynamic>? ?? const {};

    return CaptainDashboardData(
      ship: shipMap != null ? CaptainShipInfo.fromJson(shipMap) : null,
      quota: quotaMap != null ? CaptainQuotaInfo.fromJson(quotaMap) : null,
      catchesSummary: CaptainCatchesSummary.fromJson(summaryMap),
      recentCatches: recentList
          .whereType<Map<String, dynamic>>()
          .map(CaptainCatchItem.fromJson)
          .toList(),
      sealStatus: sealMap['status'] as String? ?? 'Belum Tercatat',
    );
  }
}

class CaptainShipInfo {
  const CaptainShipInfo({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.grossTonnage,
    this.length,
    this.width,
    this.yearBuilt,
    this.homePort,
    required this.active,
  });

  final int id;
  final String name;
  final String registrationNumber;
  final double grossTonnage;
  final double? length;
  final double? width;
  final int? yearBuilt;
  final String? homePort;
  final bool active;

  factory CaptainShipInfo.fromJson(Map<String, dynamic> json) {
    return CaptainShipInfo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Kapal',
      registrationNumber: json['registration_number'] as String? ?? '-',
      grossTonnage: (json['gross_tonnage'] as num?)?.toDouble() ?? 0,
      length: (json['length'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      yearBuilt: (json['year_built'] as num?)?.toInt(),
      homePort: json['home_port'] as String?,
      active: json['active'] as bool? ?? false,
    );
  }
}

class CaptainQuotaInfo {
  const CaptainQuotaInfo({
    required this.year,
    required this.totalQuotaKg,
    required this.usedQuotaKg,
    required this.remainingQuotaKg,
    required this.quotaPercentage,
  });

  final int year;
  final double totalQuotaKg;
  final double usedQuotaKg;
  final double remainingQuotaKg;
  final double quotaPercentage;

  factory CaptainQuotaInfo.fromJson(Map<String, dynamic> json) {
    return CaptainQuotaInfo(
      year: (json['year'] as num?)?.toInt() ?? 2026,
      totalQuotaKg: (json['total_quota_kg'] as num?)?.toDouble() ?? 0,
      usedQuotaKg: (json['used_quota_kg'] as num?)?.toDouble() ?? 0,
      remainingQuotaKg: (json['remaining_quota_kg'] as num?)?.toDouble() ?? 0,
      quotaPercentage: (json['quota_percentage'] as num?)?.toDouble() ?? 0,
    );
  }
}

class CaptainCatchesSummary {
  const CaptainCatchesSummary({
    required this.totalLandingsCount,
    required this.totalVolumeKg,
    required this.totalPnbp,
  });

  final int totalLandingsCount;
  final double totalVolumeKg;
  final double totalPnbp;

  factory CaptainCatchesSummary.fromJson(Map<String, dynamic> json) {
    return CaptainCatchesSummary(
      totalLandingsCount: (json['total_landings_count'] as num?)?.toInt() ?? 0,
      totalVolumeKg: (json['total_volume_kg'] as num?)?.toDouble() ?? 0,
      totalPnbp: (json['total_pnbp'] as num?)?.toDouble() ?? 0,
    );
  }
}

class CaptainCatchItem {
  const CaptainCatchItem({
    required this.date,
    required this.species,
    required this.quantity,
    required this.unit,
    required this.pnbp,
    required this.sealStatus,
  });

  final String date;
  final String species;
  final double quantity;
  final String unit;
  final double pnbp;
  final String sealStatus;

  factory CaptainCatchItem.fromJson(Map<String, dynamic> json) {
    return CaptainCatchItem(
      date: json['date'] as String? ?? '',
      species: json['species'] as String? ?? 'Ikan',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      pnbp: (json['pnbp'] as num?)?.toDouble() ?? 0,
      sealStatus: json['seal_status'] as String? ?? 'Terverifikasi',
    );
  }
}
