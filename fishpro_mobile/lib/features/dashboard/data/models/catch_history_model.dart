import 'captain_dashboard_model.dart';
import 'owner_dashboard_model.dart';

/// Unified catch-history item rendered in [CatchesTabView], [ShipDetailView],
/// and catch detail sheets.
class CatchHistoryEntry {
  const CatchHistoryEntry({
    required this.species,
    required this.quantity,
    required this.unit,
    required this.pnbp,
    required this.date,
    required this.sealStatus,
    this.shipName,
    this.shipReg,
    this.catchId,
    this.catchType,
    this.wppName,
    this.latitude,
    this.longitude,
    this.value,
    this.pnkp,
    this.tarifIndex,
    this.description,
    this.notes,
  });

  factory CatchHistoryEntry.fromOwnerLanding(OwnerLandingItem item) {
    return CatchHistoryEntry(
      species: item.species,
      quantity: item.quantity,
      unit: item.unit,
      pnbp: item.pnbp,
      date: item.date,
      sealStatus: item.sealStatus,
      shipName: item.shipName,
      shipReg: item.shipReg,
    );
  }

  factory CatchHistoryEntry.fromCaptainCatch(
    CaptainCatchItem item, {
    String? shipName,
    String? shipReg,
  }) {
    return CatchHistoryEntry(
      species: item.species,
      quantity: item.quantity,
      unit: item.unit,
      pnbp: item.pnbp,
      date: item.date,
      sealStatus: item.sealStatus,
      shipName: shipName,
      shipReg: shipReg,
    );
  }

  final String species;
  final double quantity;
  final String unit;
  final double pnbp;
  final String date;
  final String sealStatus;
  final String? shipName;
  final String? shipReg;
  final int? catchId;
  final String? catchType;
  final String? wppName;
  final double? latitude;
  final double? longitude;
  final double? value;
  final double? pnkp;
  final double? tarifIndex;
  final String? description;
  final String? notes;

  String? get formattedShipLabel {
    final name = shipName?.trim() ?? '';
    final reg = shipReg?.trim() ?? '';
    if (name.isEmpty && reg.isEmpty) return null;
    if (name.isEmpty) return reg;
    if (reg.isEmpty || name.contains(reg)) return name;
    return '$name ($reg)';
  }

  String? get catchTypeLabel {
    switch ((catchType ?? '').trim().toLowerCase()) {
      case 'pelagic':
        return 'Pelagis';
      case 'demersal':
        return 'Demersal';
      case 'reef':
        return 'Terumbu Karang';
      default:
        final raw = catchType?.trim() ?? '';
        return raw.isEmpty ? null : raw;
    }
  }

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static String? _extractShipReg(String? rawShip, String? shipName) {
    final raw = rawShip?.trim();
    if (raw == null || raw.isEmpty) return null;
    final open = raw.lastIndexOf('(');
    final close = raw.endsWith(')') ? raw.length - 1 : -1;
    if (open >= 0 && close > open + 1) {
      return raw.substring(open + 1, close).trim();
    }
    if (shipName != null && raw == shipName.trim()) return null;
    return raw;
  }

  static List<CatchHistoryEntry> listFromFishCatchJson(
    Map<String, dynamic> json,
  ) {
    final catchId = (json['id'] as num?)?.toInt();
    final date = json['catch_date'] as String? ?? '';
    final catchType = json['catch_type'] as String?;
    final shipName = json['ship_name'] as String?;
    final shipReg = _extractShipReg(json['ship'] as String?, shipName);
    final latitude = _toDouble(json['location_latitude']);
    final longitude = _toDouble(json['location_longitude']);
    final description = json['description'] as String?;
    final details = json['catch_details'] as List<dynamic>? ?? const [];

    final detailMaps = details.whereType<Map<String, dynamic>>().toList();
    if (detailMaps.isEmpty) {
      return [
        CatchHistoryEntry(
          catchId: catchId,
          species: 'Laporan Tangkapan',
          quantity: 0,
          unit: 'kg',
          pnbp: 0,
          date: date,
          sealStatus: 'Terverifikasi',
          shipName: shipName,
          shipReg: shipReg,
          catchType: catchType,
          latitude: latitude,
          longitude: longitude,
          description: description,
        ),
      ];
    }

    return [
      for (final d in detailMaps)
        CatchHistoryEntry(
          catchId: catchId,
          species: d['fish_species_name'] as String? ?? 'Ikan',
          quantity: _toDouble(d['quantity']) ?? 0,
          unit: d['unit'] as String? ?? 'kg',
          pnbp: _toDouble(d['pnbp']) ?? 0,
          date: date,
          sealStatus: 'Terverifikasi',
          shipName: shipName,
          shipReg: shipReg,
          catchType: catchType,
          wppName: d['wpp_name'] as String?,
          latitude: latitude,
          longitude: longitude,
          value: _toDouble(d['value']),
          pnkp: _toDouble(d['pnkp']),
          tarifIndex: _toDouble(d['tarif_index']),
          description: description,
          notes: d['notes'] as String?,
        ),
    ];
  }
}

/// Paginated response wrapper for `GET /api/catches/fish-catches/?page=N`.
class CatchHistoryPage {
  const CatchHistoryPage({
    required this.entries,
    required this.totalCount,
    required this.hasNext,
    required this.hasPrevious,
  });

  final List<CatchHistoryEntry> entries;
  final int totalCount;
  final bool hasNext;
  final bool hasPrevious;

  factory CatchHistoryPage.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as List<dynamic>? ?? const [];
    final entries = <CatchHistoryEntry>[
      for (final item in results.whereType<Map<String, dynamic>>())
        ...CatchHistoryEntry.listFromFishCatchJson(item),
    ];
    return CatchHistoryPage(
      entries: entries,
      totalCount: (json['count'] as num?)?.toInt() ?? entries.length,
      hasNext: json['next'] != null,
      hasPrevious: json['previous'] != null,
    );
  }
}
