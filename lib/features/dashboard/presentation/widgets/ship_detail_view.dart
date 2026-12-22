import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/boat_illustration.dart';
import '../../data/models/captain_dashboard_model.dart';
import '../../data/models/owner_dashboard_model.dart';
import 'catches_tab_view.dart';
import 'dashboard_widgets.dart';
import 'ship_picture_card.dart';

/// Ship detail view matching `preview.html` Detail view, supporting both
/// [FleetShipItem] (owner) and [CaptainShipInfo] (captain).
class ShipDetailView extends StatelessWidget {
  const ShipDetailView({
    super.key,
    required this.name,
    required this.registrationNumber,
    required this.secondaryLabel,
    required this.secondaryValue,
    required this.active,
    required this.hasQuota,
    this.quotaPercentage,
    this.remainingQuotaKg,
    this.totalQuotaKg,
    this.extraRows = const [],
    this.catches = const [],
    this.onClose,
  });

  factory ShipDetailView.fromFleetShip(
    FleetShipItem ship, {
    List<CatchHistoryEntry> catches = const [],
    VoidCallback? onClose,
  }) {
    final captain = (ship.captainName != null &&
            ship.captainName!.trim().isNotEmpty)
        ? ship.captainName!
        : 'Belum ditugaskan';
    return ShipDetailView(
      name: ship.name,
      registrationNumber: ship.registrationNumber,
      secondaryLabel: 'Nahkoda',
      secondaryValue: captain,
      active: ship.active,
      hasQuota: ship.hasQuota,
      quotaPercentage: ship.quotaPercentage?.toDouble(),
      remainingQuotaKg: ship.remainingQuotaKg,
      totalQuotaKg: ship.totalQuotaKg,
      catches: catches,
      onClose: onClose,
    );
  }

  factory ShipDetailView.fromCaptainShip(
    CaptainShipInfo ship,
    CaptainQuotaInfo? quota, {
    List<CatchHistoryEntry> catches = const [],
    VoidCallback? onClose,
  }) {
    return ShipDetailView(
      name: ship.name,
      registrationNumber: ship.registrationNumber,
      secondaryLabel: 'Pelabuhan pangkal',
      secondaryValue:
          (ship.homePort != null && ship.homePort!.trim().isNotEmpty)
              ? ship.homePort!
              : '-',
      active: ship.active,
      hasQuota: quota != null,
      quotaPercentage: quota?.quotaPercentage,
      remainingQuotaKg: quota?.remainingQuotaKg,
      totalQuotaKg: quota?.totalQuotaKg,
      extraRows: [
        ('Gross tonnage', '${ship.grossTonnage.toStringAsFixed(1)} GT'),
        if (ship.yearBuilt != null) ('Tahun bangun', '${ship.yearBuilt}'),
      ],
      catches: catches,
      onClose: onClose,
    );
  }

  final String name;
  final String registrationNumber;
  final String secondaryLabel;
  final String secondaryValue;
  final bool active;
  final bool hasQuota;
  final double? quotaPercentage;
  final double? remainingQuotaKg;
  final double? totalQuotaKg;
  final List<(String, String)> extraRows;
  final List<CatchHistoryEntry> catches;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final status = hasQuota && quotaPercentage != null
        ? QuotaStatusInfo.fromPercentage(quotaPercentage!)
        : const QuotaStatusInfo(
            label: 'Belum Ada Kuota',
            color: AppColors.textSecondary,
          );

    final rows = <(String, String)>[
      ('Nomor registrasi', registrationNumber),
      (secondaryLabel, secondaryValue),
      ('Status kapal', active ? 'Aktif' : 'Nonaktif'),
      ...extraRows,
      (
        'Sisa kuota',
        hasQuota && quotaPercentage != null
            ? '${quotaPercentage!.toStringAsFixed(0)}%'
            : '-',
      ),
      if (remainingQuotaKg != null)
        ('Sisa kuota (kg)', DashboardFormatters.kg(remainingQuotaKg!)),
      if (totalQuotaKg != null)
        ('Total kuota', DashboardFormatters.kg(totalQuotaKg!)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onClose != null) ...[
                Material(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  child: InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Tutup',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 210,
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0.5, -0.6),
                          radius: 1.15,
                          colors: [
                            Color(0xFFFDE68A),
                            Color(0xFF7DB4F5),
                            AppColors.navyGradientStart,
                          ],
                          stops: [0.0, 0.35, 1.0],
                        ),
                      ),
                      child: Stack(
                        children: [
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: BoatIllustration(height: 160),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            bottom: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                              ),
                              child: Text(
                                status.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: status.color,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          for (final row in rows)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    row.$1,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      row.$2,
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (hasQuota && quotaPercentage != null) ...[
                            const SizedBox(height: 12),
                            QuotaProgressBar(percentage: quotaPercentage!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (catches.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text(
                  'Riwayat Penangkapan Kapal',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                for (final entry in catches) ...[
                  CatchHistoryCard(entry: entry),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
