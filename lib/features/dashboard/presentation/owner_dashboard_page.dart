import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/presentation/notifications_bell_button.dart';
import '../data/dashboard_repository.dart';
import '../data/models/owner_dashboard_model.dart';
import 'widgets/dashboard_widgets.dart';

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

  @override
  void initState() {
    super.initState();
    _future = widget.dashboardRepository.fetchOwnerDashboard();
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

  @override
  Widget build(BuildContext context) {
    final username = widget.authController.session?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard Pemilik Kapal',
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
      body: FutureBuilder<OwnerDashboardData>(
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
                _OwnerWelcomeCard(data: data),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        title: 'Total Armada',
                        value: '${data.kpi.shipsCount} Kapal',
                        subtitle: '${data.kpi.activeShipsCount} aktif beroperasi',
                        icon: Icons.directions_boat_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Rata-rata Kuota',
                        value: '${data.kpi.averageQuotaPct}%',
                        subtitle:
                            'Kritis: ${data.kpi.quotaRadar.critical} kapal',
                        icon: Icons.pie_chart_outline_rounded,
                        accentColor: AppTheme.aquaAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        title: 'Total Tangkapan',
                        value: DashboardFormatters.kg(data.kpi.totalVolumeKg),
                        subtitle: '${data.kpi.catchesCount} transaksi',
                        icon: Icons.scale_rounded,
                        accentColor: AppTheme.safeGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KpiCard(
                        title: 'Tagihan PNBP',
                        value: DashboardFormatters.rupiah(data.kpi.totalPnbp),
                        subtitle: 'Akumulasi berjalan',
                        icon: Icons.payments_outlined,
                        accentColor: AppTheme.warningAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Daftar Armada & Nahkoda',
                  trailing: Text(
                    '${data.fleet.length} kapal',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.blueGrey.shade600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (data.fleet.isEmpty)
                  const EmptySectionCard(
                    icon: Icons.directions_boat_outlined,
                    message: 'Belum ada kapal yang terdaftar pada akun Anda.',
                  )
                else
                  ...data.fleet.map((ship) => _FleetShipCard(ship: ship)),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Penimbangan Terbaru Armada'),
                const SizedBox(height: 10),
                if (data.recentLandings.isEmpty)
                  const EmptySectionCard(
                    icon: Icons.inventory_2_outlined,
                    message: 'Belum ada aktivitas pendaratan ikan tercatat.',
                  )
                else
                  ...data.recentLandings
                      .map((landing) => _LandingCard(item: landing)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OwnerWelcomeCard extends StatelessWidget {
  const _OwnerWelcomeCard({required this.data});

  final OwnerDashboardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryOcean, AppTheme.deepSea],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang,',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            data.ownerName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RadarChip(
                label: 'Aman: ${data.kpi.quotaRadar.safe}',
                color: AppTheme.safeGreen,
              ),
              _RadarChip(
                label: 'Waspada: ${data.kpi.quotaRadar.warning}',
                color: AppTheme.warningAmber,
              ),
              _RadarChip(
                label: 'Kritis: ${data.kpi.quotaRadar.critical}',
                color: AppTheme.criticalRed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RadarChip extends StatelessWidget {
  const _RadarChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FleetShipCard extends StatelessWidget {
  const _FleetShipCard({required this.ship});

  final FleetShipItem ship;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ship.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppTheme.deepSea,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: ship.active
                        ? AppTheme.safeGreen.withValues(alpha: 0.12)
                        : Colors.blueGrey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ship.active ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: ship.active
                          ? AppTheme.safeGreen
                          : Colors.blueGrey.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'No. Reg: ${ship.registrationNumber}  •  Nahkoda: ${ship.captainName ?? "Belum ditugaskan"}',
              style: TextStyle(fontSize: 12.5, color: Colors.blueGrey.shade600),
            ),
            if (ship.hasQuota && ship.quotaPercentage != null) ...[
              const SizedBox(height: 10),
              QuotaProgressBar(percentage: ship.quotaPercentage!.toDouble()),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sisa Kuota: ${ship.quotaPercentage}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (ship.remainingQuotaKg != null)
                    Text(
                      DashboardFormatters.kg(ship.remainingQuotaKg!),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade600,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LandingCard extends StatelessWidget {
  const _LandingCard({required this.item});

  final OwnerLandingItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryOcean.withValues(alpha: 0.1),
          child: const Icon(
            Icons.set_meal_rounded,
            color: AppTheme.primaryOcean,
          ),
        ),
        title: Text(
          '${item.species} (${DashboardFormatters.kg(item.quantity)})',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '${item.shipName} • ${DashboardFormatters.shortDate(item.date)}',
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
