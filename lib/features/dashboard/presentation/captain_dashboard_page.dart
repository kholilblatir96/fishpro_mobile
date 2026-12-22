import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/presentation/notifications_bell_button.dart';
import '../data/dashboard_repository.dart';
import '../data/models/captain_dashboard_model.dart';
import 'widgets/dashboard_widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    final username = widget.authController.session?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard Nahkoda',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            if (username.isNotEmpty)
              Text(
                '@$username',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey.shade500,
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
      ),
      body: FutureBuilder<CaptainDashboardData>(
        future: _future,
        builder: (context, snapshot) {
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
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (data.ship != null)
                  _CaptainShipBanner(ship: data.ship!)
                else
                  const EmptySectionCard(
                    icon: Icons.directions_boat_outlined,
                    message:
                        'Akun Anda belum tertaut dengan kapal. Hubungi Pemilik Kapal atau Admin.',
                  ),
                const SizedBox(height: 16),
                if (data.quota != null) ...[
                  _CaptainQuotaCard(quota: data.quota!),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        title: 'Total Tangkapan',
                        value: DashboardFormatters.kg(
                          data.catchesSummary.totalVolumeKg,
                        ),
                        subtitle:
                            '${data.catchesSummary.totalLandingsCount} kali pendaratan',
                        icon: Icons.scale_rounded,
                        accentColor: AppTheme.safeGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Total PNBP',
                        value: DashboardFormatters.rupiah(
                          data.catchesSummary.totalPnbp,
                        ),
                        subtitle: 'Status: ${data.sealStatus}',
                        icon: Icons.verified_outlined,
                        accentColor: AppTheme.aquaAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: '5 Riwayat Tangkapan Terakhir',
                  trailing: Text(
                    '${data.recentCatches.length} data',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (data.recentCatches.isEmpty)
                  const EmptySectionCard(
                    icon: Icons.history_rounded,
                    message: 'Belum ada riwayat tangkapan kapal tercatat.',
                  )
                else
                  ...data.recentCatches
                      .map((item) => _CaptainCatchCard(item: item)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CaptainShipBanner extends StatelessWidget {
  const _CaptainShipBanner({required this.ship});

  final CaptainShipInfo ship;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.aquaAccent, AppTheme.deepSea],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.directions_boat_filled_rounded,
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ship.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ship.active ? 'Aktif' : 'Nonaktif',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'No. Registrasi: ${ship.registrationNumber}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'GT: ${ship.grossTonnage.toStringAsFixed(1)}',
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
              ),
              if (ship.homePort != null && ship.homePort!.isNotEmpty)
                Text(
                  'Pelabuhan: ${ship.homePort}',
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
              if (ship.yearBuilt != null)
                Text(
                  'Tahun: ${ship.yearBuilt}',
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CaptainQuotaCard extends StatelessWidget {
  const _CaptainQuotaCard({required this.quota});

  final CaptainQuotaInfo quota;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kuota Penangkapan ${quota.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppTheme.deepSea,
                  ),
                ),
                Text(
                  'Sisa ${quota.quotaPercentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryOcean,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            QuotaProgressBar(percentage: quota.quotaPercentage),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Terpakai: ${DashboardFormatters.kg(quota.usedQuotaKg)}',
                  style: TextStyle(fontSize: 12.5, color: Colors.blueGrey.shade600),
                ),
                Text(
                  'Tersisa: ${DashboardFormatters.kg(quota.remainingQuotaKg)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.deepSea,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptainCatchCard extends StatelessWidget {
  const _CaptainCatchCard({required this.item});

  final CaptainCatchItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.aquaAccent.withValues(alpha: 0.12),
          child: const Icon(
            Icons.set_meal_rounded,
            color: AppTheme.aquaAccent,
          ),
        ),
        title: Text(
          '${item.species} • ${DashboardFormatters.kg(item.quantity)}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '${DashboardFormatters.shortDate(item.date)} • ${item.sealStatus}',
          style: const TextStyle(fontSize: 12.5),
        ),
        trailing: Text(
          DashboardFormatters.rupiah(item.pnbp),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.deepSea,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
