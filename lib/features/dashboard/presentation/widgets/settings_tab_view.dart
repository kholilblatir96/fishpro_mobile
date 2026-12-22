import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';

/// Settings tab matching `preview.html` Pengaturan view.
/// Tapping the profile card opens [ProfileDetailPage] containing
/// profile information and password change action.
class SettingsTabView extends StatefulWidget {
  const SettingsTabView({
    super.key,
    required this.displayName,
    required this.roleLabel,
    required this.largeTextEnabled,
    required this.onLargeTextChanged,
    required this.onChangePassword,
    required this.onLogout,
    this.username = '',
    this.profile = const {},
    this.avatarSvg,
  });

  final String displayName;
  final String roleLabel;
  final bool largeTextEnabled;
  final ValueChanged<bool> onLargeTextChanged;
  final VoidCallback onChangePassword;
  final VoidCallback onLogout;
  final String username;
  final Map<String, dynamic> profile;
  final String? avatarSvg;

  @override
  State<SettingsTabView> createState() => _SettingsTabViewState();
}

class _SettingsTabViewState extends State<SettingsTabView> {
  bool _notificationsPlaceholder = true;

  void _showInfoDialog(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _openProfileDetail() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileDetailPage(
          displayName: widget.displayName,
          roleLabel: widget.roleLabel,
          username: widget.username,
          profile: widget.profile,
          avatarSvg: widget.avatarSvg,
          onChangePassword: widget.onChangePassword,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pengaturan',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: InkWell(
                    onTap: _openProfileDetail,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _AvatarBadge(
                            avatarSvg: widget.avatarSvg,
                            size: 44,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.displayName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  widget.roleLabel,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionHeading('Aplikasi'),
                const SizedBox(height: 8),
                _SettingsCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Notifikasi',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Preferensi lokal (placeholder)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: _notificationsPlaceholder,
                            onChanged: (v) {
                              setState(() => _notificationsPlaceholder = v);
                            },
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Teks lebih besar',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: widget.largeTextEnabled,
                            onChanged: widget.onLargeTextChanged,
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      _SettingsNavRow(
                        icon: Icons.language_rounded,
                        title: 'Bahasa',
                        trailingText: 'Indonesia',
                        onTap: () => _showInfoDialog(
                          'Bahasa Aplikasi',
                          'FishPro Mobile saat ini menggunakan Bahasa Indonesia sebagai bahasa resmi operasional KKP.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionHeading('Bantuan & Dukungan'),
                const SizedBox(height: 8),
                _SettingsCard(
                  child: Column(
                    children: [
                      _SettingsNavRow(
                        icon: Icons.menu_book_rounded,
                        title: 'Panduan Penggunaan',
                        onTap: () => _showInfoDialog(
                          'Panduan Penggunaan',
                          '• Beranda: pantau ringkasan kuota armada/kapal, tangkapan, dan tagihan PNBP.\n'
                          '• Kapal: lihat daftar kapal, filter status kuota (Aman ≥ 35%, Waspada ≥ 15%, Kritis < 15%), dan detail kapal.\n'
                          '• Notifikasi: pantau pemberitahuan tangkapan dan status kuota terbaru.',
                        ),
                      ),
                      const Divider(height: 20),
                      _SettingsNavRow(
                        icon: Icons.support_agent_rounded,
                        title: 'Hubungi Dukungan KKP',
                        onTap: () => _showInfoDialog(
                          'Dukungan KKP',
                          'Untuk kendala verifikasi akun, penugasan kapal, atau kuota penangkapan, hubungi administrator pelabuhan atau layanan pusat FishPro KKP.',
                        ),
                      ),
                      const Divider(height: 20),
                      _SettingsNavRow(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Kebijakan Privasi',
                        onTap: () => _showInfoDialog(
                          'Kebijakan Privasi',
                          'Data akun, kapal, dan transaksi tangkapan dikelola secara terenkripsi untuk keperluan pencatatan resmi Kementerian Kelautan dan Perikanan RI.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionHeading('Tentang'),
                const SizedBox(height: 8),
                const _SettingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'FishPro',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'v1.0.0',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        '© 2026 Kementerian Kelautan dan Perikanan RI',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: widget.onLogout,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Keluar'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Profile detail screen opened when tapping the user profile card in Settings.
class ProfileDetailPage extends StatelessWidget {
  const ProfileDetailPage({
    super.key,
    required this.displayName,
    required this.roleLabel,
    required this.username,
    required this.profile,
    required this.onChangePassword,
    this.avatarSvg,
  });

  final String displayName;
  final String roleLabel;
  final String username;
  final Map<String, dynamic> profile;
  final VoidCallback onChangePassword;
  final String? avatarSvg;

  String _str(String key) {
    final val = profile[key];
    if (val == null) return '';
    return val.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final fullName = _str('full_name').isNotEmpty
        ? _str('full_name')
        : (_str('name').isNotEmpty ? _str('name') : displayName);
    final email = _str('email');
    final phone = _str('phone');
    final address = _str('address');
    final ownerType = _str('owner_type');
    final licenseNumber = _str('license_number');

    final infoRows = <(String, String)>[
      if (username.isNotEmpty) ('Username', '@$username'),
      ('Nama lengkap', fullName),
      ('Peran', roleLabel),
      ('Email', email.isNotEmpty ? email : '-'),
      ('Nomor telepon', phone.isNotEmpty ? phone : '-'),
      if (ownerType.isNotEmpty)
        (
          'Tipe pemilik',
          ownerType == 'company'
              ? 'Perusahaan'
              : ownerType == 'individual'
                  ? 'Perorangan'
                  : ownerType,
        ),
      if (licenseNumber.isNotEmpty) ('Nomor lisensi', licenseNumber),
      ('Alamat', address.isNotEmpty ? address : '-'),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Material(
                          color: AppColors.background,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 24,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Profil Akun',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SettingsCard(
                      child: Row(
                        children: [
                          _AvatarBadge(avatarSvg: avatarSvg, size: 60),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fullName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  roleLabel,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeading('Informasi Profil'),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      child: Column(
                        children: [
                          for (var i = 0; i < infoRows.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    infoRows[i].$1,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Flexible(
                                    child: Text(
                                      infoRows[i].$2,
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < infoRows.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeading('Keamanan Akun'),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kata sandi',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          FilledButton(
                            onPressed: onChangePassword,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 18),
                            ),
                            child: const Text('Ubah'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({
    required this.avatarSvg,
    required this.size,
  });

  final String? avatarSvg;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (avatarSvg != null && avatarSvg!.trim().isNotEmpty) {
      return ClipOval(
        child: SvgPicture.string(
          avatarSvg!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        Icons.person_outline_rounded,
        size: size * 0.52,
        color: AppColors.accent,
      ),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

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
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
