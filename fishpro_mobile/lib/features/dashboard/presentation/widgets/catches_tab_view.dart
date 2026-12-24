import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../data/models/captain_dashboard_model.dart';
import '../../data/models/owner_dashboard_model.dart';
import 'dashboard_widgets.dart';

/// Unified catch-history item rendered in [CatchesTabView] and [ShipDetailView].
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
}

/// Catch history tab ("Tangkapan") replacing Notifikasi in the bottom bar.
class CatchesTabView extends StatefulWidget {
  const CatchesTabView({
    super.key,
    required this.entries,
    required this.onRefresh,
    this.showShipFilter = false,
  });

  final List<CatchHistoryEntry> entries;
  final Future<void> Function() onRefresh;
  final bool showShipFilter;

  @override
  State<CatchesTabView> createState() => _CatchesTabViewState();
}

class _CatchesTabViewState extends State<CatchesTabView> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedShip = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shipNames = <String>[
      'Semua',
      ...{
        for (final e in widget.entries)
          if (e.shipName != null && e.shipName!.trim().isNotEmpty)
            e.shipName!.trim(),
      },
    ];

    final q = _query.trim().toLowerCase();
    final filtered = widget.entries.where((e) {
      if (_selectedShip != 'Semua' && e.shipName != _selectedShip) {
        return false;
      }
      if (q.isEmpty) return true;
      final species = e.species.toLowerCase();
      final ship = (e.shipName ?? '').toLowerCase();
      final reg = (e.shipReg ?? '').toLowerCase();
      return species.contains(q) || ship.contains(q) || reg.contains(q);
    }).toList();

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Penangkapan',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.yellowBadge,
                          borderRadius: BorderRadius.circular(AppRadius.button),
                        ),
                        child: Text(
                          '${filtered.length} laporan',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SearchPillField(
                    controller: _searchController,
                    hintText: widget.showShipFilter
                        ? 'Cari kapal atau jenis ikan'
                        : 'Cari jenis ikan',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  if (widget.showShipFilter && shipNames.length > 2) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final s in shipNames) ...[
                            ChoiceChip(
                              label: Text(s),
                              selected: _selectedShip == s,
                              onSelected: (_) {
                                setState(() => _selectedShip = s);
                              },
                              selectedColor: AppColors.darkChip,
                              backgroundColor: AppColors.background,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _selectedShip == s
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                                side: BorderSide.none,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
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
                      child: const Column(
                        children: [
                          Icon(
                            Icons.set_meal_outlined,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada riwayat penangkapan.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final cols = width >= 960
                            ? 3
                            : width >= 620
                                ? 2
                                : 1;
                        final itemWidth = (width - 12 * (cols - 1)) / cols;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final entry in filtered)
                              SizedBox(
                                width: itemWidth,
                                child: CatchHistoryCard(entry: entry),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable catch report card for [CatchesTabView] and [ShipDetailView].
class CatchHistoryCard extends StatelessWidget {
  const CatchHistoryCard({
    super.key,
    required this.entry,
  });

  final CatchHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.set_meal_rounded,
              size: 22,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        entry.species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navyBand,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                      ),
                      child: Text(
                        '${entry.quantity.toStringAsFixed(0)} ${entry.unit}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (entry.shipName != null && entry.shipName!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    entry.shipReg != null && entry.shipReg!.isNotEmpty
                        ? '${entry.shipName} (${entry.shipReg})'
                        : entry.shipName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${DashboardFormatters.shortDate(entry.date)} · ${entry.sealStatus}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DashboardFormatters.rupiah(entry.pnbp),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
