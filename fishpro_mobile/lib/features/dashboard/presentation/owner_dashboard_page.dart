import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/app_toast.dart';
import '../../../../core/design/widgets/skeleton_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../data/dashboard_repository.dart';
import '../data/models/owner_dashboard_model.dart';
import 'widgets/catches_tab_view.dart';
import 'widgets/dashboard_header_pill.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/floating_pill_nav.dart';
import 'widgets/settings_tab_view.dart';
import 'widgets/ship_detail_view.dart';
import 'widgets/ship_picture_card.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({
    super.key,
    required this.authController,
    required this.dashboardRepository,
    this.notificationsRepository,
    this.themeController,
  });

  final AuthController authController;
  final DashboardRepository dashboardRepository;
  final NotificationsRepository? notificationsRepository;
  final ThemeController? themeController;

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  late Future<OwnerDashboardData> _future;
  final _homeSearchController = TextEditingController();
  final _fleetSearchController = TextEditingController();

  int _tabIndex = 0;
  bool _largeText = false;
  String _homeQuery = '';
  String _fleetQuery = '';
  String _fleetStatusFilter = 'Semua';
  FleetShipItem? _selectedShip;

  @override
  void initState() {
    super.initState();
    _future = widget.dashboardRepository.fetchOwnerDashboard();
  }

  @override
  void dispose() {
    _homeSearchController.dispose();
    _fleetSearchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = widget.dashboardRepository.fetchOwnerDashboard();
    });
  }

  Future<void> _confirmLogout() async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final confirmed = await showLogoutConfirmDialog(
      context,
      onConfirm: widget.authController.logout,
    );
    if (confirmed && overlay != null && overlay.mounted) {
      showAppToast(
        overlay,
        type: AppToastType.success,
        title: 'Berhasil keluar',
        message: 'Anda telah keluar dari FishPro.',
      );
    }
  }

  void _openNotificationsPage() {
    context.push(AppRoutes.notifications);
  }

  void _openChangePassword() {
    context.push(AppRoutes.forgotPassword);
  }

  List<FleetShipItem> _filterShips(
    List<FleetShipItem> fleet,
    String query,
    String statusFilter,
  ) {
    final q = query.trim().toLowerCase();
    return fleet.where((ship) {
      if (statusFilter != 'Semua') {
        final label = QuotaStatusInfo.fromShip(ship).label;
        if (label != statusFilter) return false;
      }
      if (q.isEmpty) return true;
      final name = ship.name.toLowerCase();
      final reg = ship.registrationNumber.toLowerCase();
      final captain = (ship.captainName ?? '').toLowerCase();
      return name.contains(q) || reg.contains(q) || captain.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final baseMedia = MediaQuery.of(context);
    final scaledMedia = _largeText
        ? baseMedia.copyWith(textScaler: const TextScaler.linear(1.15))
        : baseMedia;

    return MediaQuery(
      data: scaledMedia,
      child: Scaffold(
        backgroundColor: context.pageBg,
        body: Stack(
          children: [
            FutureBuilder<OwnerDashboardData>(
              future: _future,
              builder: (context, snapshot) {
                final headerName = snapshot.data?.ownerName ??
                    widget.authController.session?.username ??
                    'Pemilik Kapal';

                Widget content;
                if (_tabIndex == 3 && _selectedShip == null) {
                  content = SettingsTabView(
                    displayName: headerName,
                    roleLabel: 'Pemilik Kapal',
                    username: widget.authController.session?.username ?? '',
                    profile: widget.authController.session?.profile ?? const {},
                    avatarSvg: widget.authController.session?.roleAvatarSvg,
                    largeTextEnabled: _largeText,
                    onLargeTextChanged: (v) => setState(() => _largeText = v),
                    onChangePassword: _openChangePassword,
                    onUpdateProfile: widget.authController.updateProfile,
                    onLogout: _confirmLogout,
                  );
                } else if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  content = const DashboardSkeletonView();
                } else if (snapshot.hasError) {
                  content = DashboardErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                } else {
                  final data = snapshot.data!;
                  if (_selectedShip != null) {
                    final shipCatches = data.recentLandings
                        .where((l) =>
                            l.shipReg == _selectedShip!.registrationNumber ||
                            l.shipName == _selectedShip!.name)
                        .map(CatchHistoryEntry.fromOwnerLanding)
                        .toList();
                    content = ShipDetailView.fromFleetShip(
                      _selectedShip!,
                      loadExtraDetail:
                          widget.dashboardRepository.fetchShipDetail,
                      catches: shipCatches,
                      onClose: () => setState(() => _selectedShip = null),
                    );
                  } else if (_tabIndex == 1) {
                    content = _buildFleetTab(data);
                  } else if (_tabIndex == 2) {
                    content = CatchesTabView(
                      entries: data.recentLandings
                          .map(CatchHistoryEntry.fromOwnerLanding)
                          .toList(),
                      showShipFilter: true,
                      loadCatchesPage:
                          widget.dashboardRepository.fetchCatchHistoryPage,
                      onRefresh: () async => _reload(),
                    );
                  } else {
                    content = _buildHomeTab(data);
                  }
                }

                final showHomeHeader = _tabIndex == 0 && _selectedShip == null;

                return SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      if (showHomeHeader)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1100),
                              child: DashboardHeaderPill(
                                roleLabel: 'Dashboard Pemilik Kapal',
                                displayName: headerName,
                                avatarSvg: widget
                                    .authController.session?.roleAvatarSvg,
                                notificationsRepository:
                                    widget.notificationsRepository,
                                onNotificationsTap: _openNotificationsPage,
                                themeController: widget.themeController,
                              ),
                            ),
                          ),
                        ),
                      Expanded(child: content),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingPillNav(
                currentIndex: _tabIndex,
                tabs: const [
                  FloatingNavTab(
                    label: 'Beranda',
                    icon: Icons.home_rounded,
                  ),
                  FloatingNavTab(
                    label: 'Kapal',
                    icon: Icons.directions_boat_filled_rounded,
                  ),
                  FloatingNavTab(
                    label: 'Tangkapan',
                    icon: Icons.receipt_long_rounded,
                  ),
                  FloatingNavTab(
                    label: 'Pengaturan',
                    icon: Icons.tune_rounded,
                  ),
                ],
                onTap: (index) {
                  setState(() {
                    _selectedShip = null;
                    _tabIndex = index;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab(OwnerDashboardData data) {
    final kpi = data.kpi;
    final radar = kpi.quotaRadar;
    final filteredFleet = _filterShips(data.fleet, _homeQuery, 'Semua');
    final heroSub = radar.critical > 0
        ? '${radar.safe} aman, ${radar.warning} waspada, ${radar.critical} kritis'
        : '${radar.safe} aman, ${radar.warning} waspada';

    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchPillField(
                    controller: _homeSearchController,
                    hintText: 'Cari kapal atau nahkoda',
                    onChanged: (v) => setState(() => _homeQuery = v),
                  ),
                  const SizedBox(height: 12),
                  HeroQuotaBanner(
                    eyebrow: 'Rata-rata kuota armada',
                    value: '${kpi.averageQuotaPct}%',
                    subtitle: heroSub,
                  ),
                  const SizedBox(height: 14),
                  _buildResponsiveKpiGrid(kpi),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Armada Anda',
                        style: TextStyle(
                          fontSize: 18,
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
                          '${data.fleet.length} kapal',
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
                  _buildFleetGrid(filteredFleet),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tangkapan Terbaru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.fgPrimary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _tabIndex = 2),
                        child: const Text('Lihat semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildRecentLandingsGrid(data.recentLandings),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFleetTab(OwnerDashboardData data) {
    final filtered =
        _filterShips(data.fleet, _fleetQuery, _fleetStatusFilter);
    final totalCount = data.fleet.length;
    final safeCount = data.fleet
        .where((s) => QuotaStatusInfo.fromShip(s).label == 'Aman')
        .length;
    final warnCount = data.fleet
        .where((s) => QuotaStatusInfo.fromShip(s).label == 'Waspada')
        .length;
    final critCount = data.fleet
        .where((s) => QuotaStatusInfo.fromShip(s).label == 'Kritis')
        .length;

    final filters = [
      ('Semua', totalCount, const Color(0xFF3B82F6)),
      ('Aman', safeCount, AppColors.success),
      ('Waspada', warnCount, AppColors.warningAmber),
      ('Kritis', critCount, AppColors.error),
    ];

    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Daftar Kapal',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SearchPillField(
                    controller: _fleetSearchController,
                    hintText: 'Cari kapal atau nahkoda',
                    onChanged: (v) => setState(() => _fleetQuery = v),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 12,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final f in filters) ...[
                              _FleetFilterPill(
                                label: f.$1,
                                count: f.$2,
                                dotColor: f.$3,
                                selected: _fleetStatusFilter == f.$1,
                                onTap: () {
                                  setState(() => _fleetStatusFilter = f.$1);
                                },
                              ),
                              if (f != filters.last) const SizedBox(width: 4),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildFleetGrid(filtered),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveKpiGrid(OwnerKpi kpi) {
    final cards = [
      KpiCard(
        title: 'Total Armada',
        value: '${kpi.shipsCount} Kapal',
        subtitle: '${kpi.activeShipsCount} aktif beroperasi',
        icon: Icons.directions_boat_filled_rounded,
        accentColor: AppColors.accent,
      ),
      KpiCard(
        title: 'Rata-rata Kuota',
        value: '${kpi.averageQuotaPct}%',
        subtitle: 'Kritis: ${kpi.quotaRadar.critical} kapal',
        icon: Icons.pie_chart_rounded,
        accentColor: AppColors.darkChip,
      ),
      KpiCard(
        title: 'Total Tangkapan',
        value: DashboardFormatters.kg(kpi.totalVolumeKg),
        subtitle: '${kpi.catchesCount} transaksi',
        icon: Icons.scale_rounded,
        accentColor: AppColors.success,
      ),
      KpiCard(
        title: 'Tagihan PNBP',
        value: DashboardFormatters.rupiah(kpi.totalPnbp),
        subtitle: 'Akumulasi berjalan',
        icon: Icons.payments_rounded,
        accentColor: AppColors.warningText,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 900 ? 4 : 2;
        final itemWidth = (width - 12 * (cols - 1)) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final card in cards)
              SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }

  Widget _buildRecentLandingsGrid(List<OwnerLandingItem> landings) {
    if (landings.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Text(
          'Belum ada tangkapan terbaru.',
          style: TextStyle(color: context.fgSecondary),
        ),
      );
    }

    return LayoutBuilder(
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
            for (final item in landings)
              SizedBox(
                width: itemWidth,
                child: CatchHistoryCard(
                  entry: CatchHistoryEntry.fromOwnerLanding(item),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFleetGrid(List<FleetShipItem> ships) {
    if (ships.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: const Text(
          'Tidak ada kapal yang cocok.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 960
            ? 4
            : width >= 680
                ? 3
                : width >= 440
                    ? 2
                    : 1;
        final itemWidth = (width - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final ship in ships)
              SizedBox(
                width: itemWidth,
                child: ShipPictureCard(
                  ship: ship,
                  onTap: () => setState(() => _selectedShip = ship),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FleetFilterPill extends StatelessWidget {
  const _FleetFilterPill({
    required this.label,
    required this.count,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 16 : 13,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.darkChip : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: selected ? 9 : 8,
                height: selected ? 9 : 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                child: Text(label),
              ),
              const SizedBox(width: 5),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.72)
                      : AppColors.textSecondary,
                ),
                child: Text('$count'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
