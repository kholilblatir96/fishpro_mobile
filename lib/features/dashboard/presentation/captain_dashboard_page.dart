import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/boat_illustration.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/forgot_password_page.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/presentation/notifications_bell_button.dart';
import '../data/dashboard_repository.dart';
import '../data/models/captain_dashboard_model.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/floating_pill_nav.dart';
import 'widgets/notifications_tab_view.dart';
import 'widgets/settings_tab_view.dart';
import 'widgets/ship_detail_view.dart';
import 'widgets/ship_picture_card.dart';

class CaptainDashboardPage extends StatefulWidget {
  const CaptainDashboardPage({
    super.key,
    required this.authController,
    required this.dashboardRepository,
    this.notificationsRepository,
  });

  final AuthController authController;
  final DashboardRepository dashboardRepository;
  final NotificationsRepository? notificationsRepository;

  @override
  State<CaptainDashboardPage> createState() => _CaptainDashboardPageState();
}

class _CaptainDashboardPageState extends State<CaptainDashboardPage> {
  late Future<CaptainDashboardData> _future;

  int _tabIndex = 0;
  int _unreadCount = 0;
  bool _largeText = false;

  @override
  void initState() {
    super.initState();
    _future = widget.dashboardRepository.fetchCaptainDashboard();
  }

  void _reload() {
    setState(() {
      _future = widget.dashboardRepository.fetchCaptainDashboard();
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
            FutureBuilder<CaptainDashboardData>(
              future: _future,
              builder: (context, snapshot) {
                if (_tabIndex == 2) {
                  return NotificationsTabView(
                    repository: widget.notificationsRepository,
                    onUnreadChanged: (c) {
                      if (mounted && c != _unreadCount) {
                        setState(() => _unreadCount = c);
                      }
                    },
                  );
                }

                if (_tabIndex == 3) {
                  final shipName = snapshot.data?.ship?.name;
                  final displayName =
                      shipName ?? widget.authController.session?.username ?? 'Nahkoda';
                  return SettingsTabView(
                    displayName: displayName,
                    roleLabel: 'Nahkoda',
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
                if (_tabIndex == 1) {
                  return _buildShipTab(data);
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
                onTap: (index) => setState(() => _tabIndex = index),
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
            'Dashboard Nahkoda',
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

  Widget _buildHomeTab(CaptainDashboardData data) {
    final ship = data.ship;
    final quota = data.quota;
    final quotaPct = quota?.quotaPercentage ?? 0;
    final statusInfo = quota != null
        ? QuotaStatusInfo.fromPercentage(quotaPct)
        : const QuotaStatusInfo(
            label: 'Belum Ada Kuota',
            color: AppColors.textSecondary,
          );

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
                        Icons.directions_boat_filled_rounded,
                        size: 16,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          ship != null ? ship.name : 'Belum ada kapal ditugaskan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (ship != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '(${ship.registrationNumber})',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  HeroQuotaBanner(
                    eyebrow: 'Sisa kuota kapal',
                    value: quota != null
                        ? '${quotaPct.toStringAsFixed(0)}%'
                        : '-',
                    subtitle: quota != null
                        ? 'Status ${statusInfo.label} · ${DashboardFormatters.kg(quota.remainingQuotaKg)}'
                        : 'Kuota tahun berjalan belum tersedia',
                  ),
                  const SizedBox(height: 14),
                  _buildCaptainKpis(data),
                  const SizedBox(height: 18),
                  const Text(
                    'Riwayat Tangkapan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCatchesGrid(data.recentCatches),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShipTab(CaptainDashboardData data) {
    final ship = data.ship;
    if (ship == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: const Text(
              'Belum ada kapal yang ditugaskan untuk akun nahkoda ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }
    return ShipDetailView.fromCaptainShip(ship, data.quota);
  }

  Widget _buildCaptainKpis(CaptainDashboardData data) {
    final summary = data.catchesSummary;
    final cards = [
      KpiCard(
        title: 'Total Tangkapan',
        value: DashboardFormatters.kg(summary.totalVolumeKg),
        subtitle: '${summary.totalLandingsCount} pendaratan',
        icon: Icons.scale_rounded,
        accentColor: AppColors.success,
      ),
      KpiCard(
        title: 'Tagihan PNBP',
        value: DashboardFormatters.rupiah(summary.totalPnbp),
        subtitle: 'Akumulasi berjalan',
        icon: Icons.payments_rounded,
        accentColor: AppColors.warningText,
      ),
      KpiCard(
        title: 'Status Segel',
        value: data.sealStatus,
        subtitle: 'Verifikasi dermaga',
        icon: Icons.verified_user_rounded,
        accentColor: AppColors.accent,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 720 ? 3 : 2;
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

  Widget _buildCatchesGrid(List<CaptainCatchItem> items) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: const Text(
          'Belum ada riwayat tangkapan.',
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
            for (final item in items)
              SizedBox(
                width: itemWidth,
                child: _CatchCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _CatchCard extends StatelessWidget {
  const _CatchCard({required this.item});

  final CaptainCatchItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            height: 112,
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
                    child: BoatIllustration(height: 88),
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.set_meal_rounded,
                          size: 13,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.sealStatus,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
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
                        '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        DashboardFormatters.shortDate(item.date),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        DashboardFormatters.rupiah(item.pnbp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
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
    );
  }
}
