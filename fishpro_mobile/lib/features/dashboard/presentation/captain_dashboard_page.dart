import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/app_toast.dart';
import '../../../../core/design/widgets/boat_illustration.dart';
import '../../../../core/design/widgets/skeleton_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../data/dashboard_repository.dart';
import '../data/models/captain_dashboard_model.dart';
import 'widgets/catches_tab_view.dart';
import 'widgets/dashboard_header_pill.dart';
import 'widgets/dashboard_widgets.dart';
import 'widgets/floating_pill_nav.dart';
import 'widgets/settings_tab_view.dart';
import 'widgets/ship_detail_view.dart';
import 'widgets/ship_picture_card.dart';

class CaptainDashboardPage extends StatefulWidget {
  const CaptainDashboardPage({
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
  State<CaptainDashboardPage> createState() => _CaptainDashboardPageState();
}

class _CaptainDashboardPageState extends State<CaptainDashboardPage> {
  late Future<CaptainDashboardData> _future;

  int _tabIndex = 0;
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
            FutureBuilder<CaptainDashboardData>(
              future: _future,
              builder: (context, snapshot) {
                final headerName = snapshot.data?.ship?.name ??
                    widget.authController.session?.username ??
                    'Nahkoda';

                Widget content;
                if (_tabIndex == 3) {
                  content = SettingsTabView(
                    displayName: headerName,
                    roleLabel: 'Nahkoda',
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
                  if (_tabIndex == 1) {
                    content = _buildShipTab(data);
                  } else if (_tabIndex == 2) {
                    content = CatchesTabView(
                      entries: data.recentCatches
                          .map(
                            (c) => CatchHistoryEntry.fromCaptainCatch(
                              c,
                              shipName: data.ship?.name,
                              shipReg: data.ship?.registrationNumber,
                            ),
                          )
                          .toList(),
                      loadCatchesPage:
                          widget.dashboardRepository.fetchCatchHistoryPage,
                      onRefresh: () async => _reload(),
                    );
                  } else {
                    content = _buildHomeTab(data);
                  }
                }

                final showHomeHeader = _tabIndex == 0;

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
                                roleLabel: 'Dashboard Nahkoda',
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
                onTap: (index) => setState(() => _tabIndex = index),
              ),
            ),
          ],
        ),
      ),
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
                  HeroQuotaBanner(
                    eyebrow: ship != null
                        ? 'Sisa kuota · ${ship.registrationNumber}'
                        : 'Sisa kuota kapal',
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
                  _buildCatchesGrid(data.recentCatches, data.ship),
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
    return ShipDetailView.fromCaptainShip(
      ship,
      data.quota,
      catches: data.recentCatches
          .map(
            (c) => CatchHistoryEntry.fromCaptainCatch(
              c,
              shipName: ship.name,
              shipReg: ship.registrationNumber,
            ),
          )
          .toList(),
    );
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

  Widget _buildCatchesGrid(
    List<CaptainCatchItem> items,
    CaptainShipInfo? ship,
  ) {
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
                child: _CatchCard(
                  item: item,
                  onTap: () => showCatchDetailSheet(
                    context,
                    CatchHistoryEntry.fromCaptainCatch(
                      item,
                      shipName: ship?.name,
                      shipReg: ship?.registrationNumber,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CatchCard extends StatelessWidget {
  const _CatchCard({
    required this.item,
    required this.onTap,
  });

  final CaptainCatchItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
          ),
        ),
      ),
    );
  }
}
