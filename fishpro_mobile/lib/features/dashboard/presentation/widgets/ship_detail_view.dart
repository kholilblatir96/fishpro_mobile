import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/boat_illustration.dart';
import '../../data/dashboard_repository.dart';
import '../../data/models/captain_dashboard_model.dart';
import '../../data/models/owner_dashboard_model.dart';
import 'catches_tab_view.dart';
import 'dashboard_widgets.dart';
import 'ship_picture_card.dart';

/// Ship detail view matching `preview.html` Detail view, supporting both
/// [FleetShipItem] (owner) and [CaptainShipInfo] (captain), and enriching
/// owner ship specs from `GET /api/ships/ships/{id}/`.
class ShipDetailView extends StatefulWidget {
  const ShipDetailView({
    super.key,
    required this.name,
    required this.registrationNumber,
    required this.secondaryLabel,
    required this.secondaryValue,
    required this.active,
    required this.hasQuota,
    this.shipId,
    this.loadExtraDetail,
    this.quotaPercentage,
    this.remainingQuotaKg,
    this.totalQuotaKg,
    this.extraRows = const [],
    this.catches = const [],
    this.onClose,
  });

  factory ShipDetailView.fromFleetShip(
    FleetShipItem ship, {
    Future<ShipDetailExtra?> Function(int shipId)? loadExtraDetail,
    List<CatchHistoryEntry> catches = const [],
    VoidCallback? onClose,
  }) {
    final captain = (ship.captainName != null &&
            ship.captainName!.trim().isNotEmpty)
        ? ship.captainName!
        : 'Belum ditugaskan';
    return ShipDetailView(
      shipId: ship.id,
      loadExtraDetail: loadExtraDetail,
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
    final dimText = _formatDimensions(ship.length, ship.width);
    return ShipDetailView(
      name: ship.name,
      registrationNumber: ship.registrationNumber,
      secondaryLabel: 'Pelabuhan asal',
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
        if (dimText != null) ('Dimensi (P × L)', dimText),
        if (ship.yearBuilt != null) ('Tahun dibuat', '${ship.yearBuilt}'),
      ],
      catches: catches,
      onClose: onClose,
    );
  }

  static String? _formatDimensions(double? length, double? width) {
    if (length == null && width == null) return null;
    final l = length != null ? '${length.toStringAsFixed(1)} m' : '-';
    final w = width != null ? '${width.toStringAsFixed(1)} m' : '-';
    return '$l × $w';
  }

  final int? shipId;
  final Future<ShipDetailExtra?> Function(int shipId)? loadExtraDetail;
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
  State<ShipDetailView> createState() => _ShipDetailViewState();
}

class _ShipDetailViewState extends State<ShipDetailView> {
  ShipDetailExtra? _fetchedExtra;

  @override
  void initState() {
    super.initState();
    _loadExtra();
  }

  @override
  void didUpdateWidget(covariant ShipDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shipId != widget.shipId) {
      _fetchedExtra = null;
      _loadExtra();
    }
  }

  Future<void> _loadExtra() async {
    final id = widget.shipId;
    final loader = widget.loadExtraDetail;
    if (id == null || loader == null) return;
    final extra = await loader(id);
    if (!mounted || extra == null) return;
    setState(() => _fetchedExtra = extra);
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.hasQuota && widget.quotaPercentage != null
        ? QuotaStatusInfo.fromPercentage(widget.quotaPercentage!)
        : const QuotaStatusInfo(
            label: 'Belum Ada Kuota',
            color: AppColors.textSecondary,
          );

    final extra = _fetchedExtra;
    final dynamicRows = <(String, String)>[
      if (extra != null) ...[
        (
          'Pelabuhan asal',
          (extra.homePort != null && extra.homePort!.trim().isNotEmpty)
              ? extra.homePort!.trim()
              : '-',
        ),
        (
          'Gross tonnage',
          extra.grossTonnage != null
              ? '${extra.grossTonnage!.toStringAsFixed(1)} GT'
              : '-',
        ),
        (
          'Dimensi (P × L)',
          ShipDetailView._formatDimensions(extra.length, extra.width) ?? '-',
        ),
        (
          'Tahun dibuat',
          extra.yearBuilt != null ? '${extra.yearBuilt}' : '-',
        ),
      ],
    ];

    final rows = <(String, String)>[
      ('Nomor registrasi', widget.registrationNumber),
      (widget.secondaryLabel, widget.secondaryValue),
      ('Status kapal', widget.active ? 'Aktif' : 'Nonaktif'),
      ...widget.extraRows,
      ...dynamicRows,
      (
        'Sisa kuota',
        widget.hasQuota && widget.quotaPercentage != null
            ? '${widget.quotaPercentage!.toStringAsFixed(0)}%'
            : '-',
      ),
      if (widget.remainingQuotaKg != null)
        ('Sisa kuota (kg)', DashboardFormatters.kg(widget.remainingQuotaKg!)),
      if (widget.totalQuotaKg != null)
        ('Total kuota', DashboardFormatters.kg(widget.totalQuotaKg!)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.onClose != null) ...[
                Material(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  child: InkWell(
                    onTap: widget.onClose,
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
                            widget.name,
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
                          if (widget.hasQuota &&
                              widget.quotaPercentage != null) ...[
                            const SizedBox(height: 12),
                            QuotaProgressBar(percentage: widget.quotaPercentage!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.catches.isNotEmpty) ...[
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
                for (final entry in widget.catches) ...[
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
