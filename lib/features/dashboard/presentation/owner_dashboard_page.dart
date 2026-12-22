import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/forgot_password_page.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/presentation/notifications_bell_button.dart';
import '../data/dashboard_repository.dart';
import '../data/models/owner_dashboard_model.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/floating_pill_nav.dart';
import 'widgets/notifications_tab_view.dart';
import 'widgets/settings_tab_view.dart';
import 'widgets/ship_detail_view.dart';
import 'widgets/ship_picture_card.dart';

class OwnerDashboardPage extends StatefulWidget {
  const OwnerDashboardPage({
    super.key,
    required this.authController,
    required this.dashboardRepository,
    this.notificationsRepository,
  });

  final AuthController authController;
  final DashboardRepository dashboardRepository;
  final NotificationsRepository? notificationsRepository;

  @override
  State<OwnerDashboardPage> createState() => _OwnerDashboardPageState();
}

class _OwnerDashboardPageState extends State<OwnerDashboardPage> {
  late Future<OwnerDashboardData> _future;
  final _homeSearchController = TextEditingController();
  final _fleetSearchController = TextEditingController();

  int _tabIndex = 0;
  int _unreadCount = 0;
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari FishPro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.authController.logout();
    }
  }

  void _openChangePassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordPage(
          authController: widget.authController,
        ),
      ),
    );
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
        backgroundColor: AppColors.surface,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            FutureBuilder<OwnerDashboardData>(
              future: _future,
              builder: (context, snapshot) {
                if (_tabIndex == 2 && _selectedShip == null) {
                  return NotificationsTabView(
                    repository: widget.notificationsRepository,
                    onUnreadChanged: (c) {
                      if (mounted && c != _unreadCount) {
                        setState(() => _unreadCount = c);
                      }
                    },
                  );
                }

                if (_tabIndex == 3 && _selectedShip == null) {
                  final name = snapshot.data?.ownerName ??
                      widget.authController.session?.username ??
                      'Pemilik Kapal';
                  return SettingsTabView(
                    displayName: name,
                    roleLabel: 'Pemilik Kapal',
                    largeTextEnabled: _largeText,
                    onLargeTextChanged: (v) => setState(() => _largeText = v),
                    onChangePassword: _openChangePassword,
                    onLogout: _confirmLogout,
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return DashboardErrorView(
                    message: snapshot.error.toString(),
                    onRetry: _reload,
                  );
                }

                final data = snapshot.data!;
                if (_selectedShip != null) {
                  return ShipDetailView.fromFleetShip(
                    _selectedShip!,
                    onClose: () => setState(() => _selectedShip = null),
                  );
                }

                if (_tabIndex == 1) {
                  return _buildFleetTab(data);
                }
                return _buildHomeTab(data);
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingPillNav(
                currentIndex: _tabIndex,
                tabs: [
                  const FloatingNavTab(
                    label: 'Beranda',
                    icon: Icons.home_rounded,
                  ),
                  const FloatingNavTab(
                    label: 'Kapal',
                    icon: Icons.directions_boat_filled_rounded,
                  ),
                  FloatingNavTab(
                    label: 'Notifikasi',
                    icon: Icons.notifications_rounded,
                    badgeCount: _unreadCount,
                  ),
                  const FloatingNavTab(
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

  PreferredSizeWidget _buildAppBar() {
    final username = widget.authController.session?.username ?? '';
    return AppBar(
      backgroundColor: AppColors.surface,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard Pemilik Kapal',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (username.isNotEmpty)
            Text(
              '@$username',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
      actions: [
        if (widget.notificationsRepository != null)
          NotificationsBellButton(
            repository: widget.notificationsRepository!,
          ),
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: _reload,
          icon: const Icon(Icons.refresh_rounded),
        ),
        IconButton(
          tooltip: 'Keluar',
          onPressed: _confirmLogout,
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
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
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          data.ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
    const filters = ['Semua', 'Aman', 'Waspada', 'Kritis'];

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
                  const SizedBox(height: 10),
                  SearchPillField(
                    controller: _fleetSearchController,
                    hintText: 'Cari kapal atau nahkoda',
                    onChanged: (v) => setState(() => _fleetQuery = v),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in filters) ...[
                          ChoiceChip(
                            label: Text(f),
                            selected: _fleetStatusFilter == f,
                            onSelected: (_) {
                              setState(() => _fleetStatusFilter = f);
                            },
                            selectedColor: AppColors.accent,
                            backgroundColor: AppColors.background,
                            labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _fleetStatusFilter == f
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
                  const SizedBox(height: 12),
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
