import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../data/models/catch_history_model.dart';
import 'dashboard_widgets.dart';

export '../../data/models/catch_history_model.dart';

typedef CatchHistoryPageLoader = Future<CatchHistoryPage?> Function({int page});

/// Catch history tab ("Tangkapan") with search, ship filter, pagination,
/// and interactive detail sheets.
class CatchesTabView extends StatefulWidget {
  const CatchesTabView({
    super.key,
    required this.entries,
    required this.onRefresh,
    this.showShipFilter = false,
    this.loadCatchesPage,
    this.pageSize = 5,
  });

  final List<CatchHistoryEntry> entries;
  final Future<void> Function() onRefresh;
  final bool showShipFilter;
  final CatchHistoryPageLoader? loadCatchesPage;
  final int pageSize;

  @override
  State<CatchesTabView> createState() => _CatchesTabViewState();
}

class _CatchesTabViewState extends State<CatchesTabView> {
  final _searchController = TextEditingController();
  late List<CatchHistoryEntry> _entries;
  String _query = '';
  String _selectedShip = 'Semua';
  int _currentPage = 1;
  bool _usingServer = false;
  bool _loadingInitial = false;
  bool _loadingMore = false;
  bool _hasNextServerPage = false;
  int _nextServerPage = 1;

  @override
  void initState() {
    super.initState();
    _entries = widget.entries;
    if (widget.loadCatchesPage != null) {
      _loadInitialServerPage();
    }
  }

  @override
  void didUpdateWidget(covariant CatchesTabView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_usingServer && oldWidget.entries != widget.entries) {
      _entries = widget.entries;
      _currentPage = 1;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialServerPage() async {
    final loader = widget.loadCatchesPage;
    if (loader == null) return;
    setState(() => _loadingInitial = true);
    final page = await loader(page: 1);
    if (!mounted) return;
    if (page != null) {
      setState(() {
        _usingServer = true;
        _entries = page.entries;
        _hasNextServerPage = page.hasNext;
        _nextServerPage = 2;
        _currentPage = 1;
        _loadingInitial = false;
      });
    } else {
      setState(() => _loadingInitial = false);
    }
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh();
    if (widget.loadCatchesPage != null) {
      await _loadInitialServerPage();
    }
  }

  Future<void> _goToNextPage(int totalPages) async {
    if (_currentPage < totalPages) {
      setState(() => _currentPage += 1);
      return;
    }
    final loader = widget.loadCatchesPage;
    if (!_hasNextServerPage || _loadingMore || loader == null) return;

    setState(() => _loadingMore = true);
    final next = await loader(page: _nextServerPage);
    if (!mounted) return;
    if (next != null && next.entries.isNotEmpty) {
      setState(() {
        _entries = [..._entries, ...next.entries];
        _hasNextServerPage = next.hasNext;
        _nextServerPage += 1;
        _currentPage += 1;
        _loadingMore = false;
      });
    } else {
      setState(() {
        _hasNextServerPage = false;
        _loadingMore = false;
      });
    }
  }

  void _goToPrevPage() {
    if (_currentPage > 1) {
      setState(() => _currentPage -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipNames = <String>[
      'Semua',
      ...{
        for (final e in _entries)
          if (e.shipName != null && e.shipName!.trim().isNotEmpty)
            e.shipName!.trim(),
      },
    ];
    final activeShip =
        shipNames.contains(_selectedShip) ? _selectedShip : 'Semua';

    final q = _query.trim().toLowerCase();
    final filtered = _entries.where((e) {
      if (activeShip != 'Semua' && e.shipName != activeShip) {
        return false;
      }
      if (q.isEmpty) return true;
      final species = e.species.toLowerCase();
      final ship = (e.shipName ?? '').toLowerCase();
      final reg = (e.shipReg ?? '').toLowerCase();
      return species.contains(q) || ship.contains(q) || reg.contains(q);
    }).toList();

    final effectivePageSize = math.max(1, widget.pageSize);
    final totalPages = filtered.isEmpty
        ? 1
        : ((filtered.length - 1) ~/ effectivePageSize) + 1;
    final safePage = _currentPage.clamp(1, totalPages);
    final start = (safePage - 1) * effectivePageSize;
    final end = math.min(start + effectivePageSize, filtered.length);
    final pageItems =
        filtered.isEmpty ? const <CatchHistoryEntry>[] : filtered.sublist(start, end);

    return RefreshIndicator(
      onRefresh: _handleRefresh,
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
                      Text(
                        'Riwayat Penangkapan',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: context.fgPrimary,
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
                          '${filtered.length}${_hasNextServerPage ? '+' : ''} laporan',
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
                    onChanged: (v) => setState(() {
                      _query = v;
                      _currentPage = 1;
                    }),
                  ),
                  if (_loadingInitial) ...[
                    const SizedBox(height: 8),
                    const ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(99)),
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                  ],
                  if (widget.showShipFilter && shipNames.length > 2) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final s in shipNames) ...[
                            ChoiceChip(
                              label: Text(s),
                              selected: activeShip == s,
                              onSelected: (_) {
                                setState(() {
                                  _selectedShip = s;
                                  _currentPage = 1;
                                });
                              },
                              selectedColor: AppColors.darkChip,
                              backgroundColor: context.cardBg,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: activeShip == s
                                    ? Colors.white
                                    : context.fgPrimary,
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
                  if (pageItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.set_meal_outlined,
                            size: 40,
                            color: context.fgSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Belum ada riwayat penangkapan.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: context.fgSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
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
                            for (final entry in pageItems)
                              SizedBox(
                                width: itemWidth,
                                child: CatchHistoryCard(entry: entry),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    _PaginationBar(
                      currentPage: safePage,
                      totalPages: totalPages,
                      hasMoreRemote: _hasNextServerPage,
                      loadingMore: _loadingMore,
                      rangeLabel:
                          'Menampilkan ${start + 1}–$end dari ${filtered.length}${_hasNextServerPage ? '+' : ''}',
                      onPrevious: safePage > 1 && !_loadingMore
                          ? _goToPrevPage
                          : null,
                      onNext: (safePage < totalPages || _hasNextServerPage) &&
                              !_loadingMore
                          ? () => _goToNextPage(totalPages)
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.hasMoreRemote,
    required this.loadingMore,
    required this.rangeLabel,
    this.onPrevious,
    this.onNext,
  });

  final int currentPage;
  final int totalPages;
  final bool hasMoreRemote;
  final bool loadingMore;
  final String rangeLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardBg,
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
        children: [
          _PageNavButton(
            tooltip: 'Halaman sebelumnya',
            icon: Icons.chevron_left_rounded,
            onTap: onPrevious,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Halaman $currentPage dari $totalPages${hasMoreRemote ? '+' : ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: context.fgPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  rangeLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: context.fgSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _PageNavButton(
            tooltip: 'Halaman berikutnya',
            icon: Icons.chevron_right_rounded,
            loading: loadingMore,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _PageNavButton extends StatelessWidget {
  const _PageNavButton({
    required this.tooltip,
    required this.icon,
    this.loading = false,
    this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? AppColors.navyBand : context.softPillBg,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      icon,
                      size: 22,
                      color: enabled ? Colors.white : context.fgSecondary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable catch report card for [CatchesTabView] and [ShipDetailView].
class CatchHistoryCard extends StatelessWidget {
  const CatchHistoryCard({
    super.key,
    required this.entry,
    this.onTap,
  });

  final CatchHistoryEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shipLabel = entry.formattedShipLabel;
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap ?? () => showCatchDetailSheet(context, entry),
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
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
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: context.fgPrimary,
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
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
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
                    if (shipLabel != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        shipLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.fgSecondary,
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DashboardFormatters.rupiah(entry.pnbp),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: context.fgPrimary,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 17,
                              color: context.fgSecondary,
                            ),
                          ],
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
    );
  }
}

/// Opens a modal detail card displaying full specifications of [entry].
Future<void> showCatchDetailSheet(
  BuildContext context,
  CatchHistoryEntry entry,
) {
  final shipLabel = entry.formattedShipLabel;
  final catchTypeLabel = entry.catchTypeLabel;
  final wpp = entry.wppName?.trim();
  final desc = entry.description?.trim();
  final note = entry.notes?.trim();
  final noteParts = <String>[
    if (desc != null && desc.isNotEmpty) desc,
    if (note != null && note.isNotEmpty && note != desc) note,
  ];

  final rows = <(String, String)>[
    ('Tanggal penangkapan', DashboardFormatters.shortDate(entry.date)),
    if (shipLabel != null) ('Kapal', shipLabel),
    if (catchTypeLabel != null) ('Jenis penangkapan', catchTypeLabel),
    if (wpp != null && wpp.isNotEmpty) ('Wilayah (WPP)', wpp),
    if (entry.latitude != null && entry.longitude != null)
      (
        'Koordinat lokasi',
        '${entry.latitude!.toStringAsFixed(4)}, ${entry.longitude!.toStringAsFixed(4)}',
      ),
    if (entry.value != null)
      ('Nilai tangkapan', DashboardFormatters.rupiah(entry.value!)),
    if (entry.pnkp != null) ('PNKP', DashboardFormatters.rupiah(entry.pnkp!)),
    if (entry.tarifIndex != null)
      ('Tarif index', '${(entry.tarifIndex! * 100).toStringAsFixed(1)}%'),
    ('Status segel', entry.sealStatus),
    if (noteParts.isNotEmpty) ('Catatan', noteParts.join(' · ')),
  ];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.of(ctx).size.height * 0.88,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ctx.cardBg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheetTop),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ctx.dividerColor,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      gradient: const LinearGradient(
                        begin: Alignment(-0.5, -0.87),
                        end: Alignment(0.87, 0.5),
                        colors: [
                          AppColors.accentBright,
                          AppColors.navyGradientStart,
                          AppColors.navyBand,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    entry.sealStatus,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.yellowBadge,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.button),
                              ),
                              child: Text(
                                '${entry.quantity.toStringAsFixed(0)} ${entry.unit}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          entry.species,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (shipLabel != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            shipLabel,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _DetailMetricTile(
                          label: 'Berat tangkapan',
                          value:
                              '${entry.quantity.toStringAsFixed(0)} ${entry.unit}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DetailMetricTile(
                          label: 'Tagihan PNBP',
                          value: DashboardFormatters.rupiah(entry.pnbp),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: ctx.softPillBg,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      children: [
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  row.$1,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: ctx.fgSecondary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Flexible(
                                  child: Text(
                                    row.$2,
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: ctx.fgPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _DetailMetricTile extends StatelessWidget {
  const _DetailMetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: context.softPillBg,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: context.fgSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.fgPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
