import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/boat_illustration.dart';
import '../../data/models/owner_dashboard_model.dart';

/// Helper status kuota sesuai ambang `QuotaProgressBar`:
/// `>= 35%` Aman, `>= 15%` Waspada, `< 15%` Kritis.
class QuotaStatusInfo {
  const QuotaStatusInfo({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  static QuotaStatusInfo fromShip(FleetShipItem ship) {
    if (!ship.hasQuota || ship.quotaPercentage == null) {
      return const QuotaStatusInfo(
        label: 'Belum Ada Kuota',
        color: AppColors.textSecondary,
      );
    }
    return fromPercentage(ship.quotaPercentage!.toDouble());
  }

  static QuotaStatusInfo fromPercentage(double percentage) {
    if (percentage >= 35) {
      return const QuotaStatusInfo(label: 'Aman', color: AppColors.success);
    }
    if (percentage >= 15) {
      return const QuotaStatusInfo(
        label: 'Waspada',
        color: AppColors.warningText,
      );
    }
    return const QuotaStatusInfo(label: 'Kritis', color: AppColors.error);
  }
}

/// Illustrated ship card matching `preview.html` `.card` + `.pic` layout.
class ShipPictureCard extends StatelessWidget {
  const ShipPictureCard({
    super.key,
    required this.ship,
    required this.onTap,
  });

  final FleetShipItem ship;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = QuotaStatusInfo.fromShip(ship);
    final pctText = ship.hasQuota && ship.quotaPercentage != null
        ? '${ship.quotaPercentage}%'
        : '-';
    final captainLabel = (ship.captainName != null &&
            ship.captainName!.trim().isNotEmpty)
        ? ship.captainName!
        : 'Belum ditugaskan';

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 132,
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
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: BoatIllustration(height: 105),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppRadius.button),
                          ),
                          child: Text(
                            status.label,
                            style: TextStyle(
                              fontSize: 12,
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
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ship.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Nahkoda: $captainLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sisa kuota',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navyBand,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.button),
                            ),
                            child: Text(
                              pctText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
