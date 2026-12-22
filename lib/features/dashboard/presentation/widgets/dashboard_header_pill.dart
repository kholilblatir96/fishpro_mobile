import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../../../notifications/presentation/notifications_bell_button.dart';

/// Floating top pill header matching the reference design:
/// circular gradient avatar + role/name on the left,
/// notification bell, refresh, and dark logout circle on the right.
class DashboardHeaderPill extends StatelessWidget {
  const DashboardHeaderPill({
    super.key,
    required this.roleLabel,
    required this.displayName,
    required this.onRefresh,
    required this.onLogout,
    this.avatarSvg,
    this.notificationsRepository,
  });

  final String roleLabel;
  final String displayName;
  final VoidCallback onRefresh;
  final VoidCallback onLogout;
  final String? avatarSvg;
  final NotificationsRepository? notificationsRepository;

  String get _initial {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'F';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.button),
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
          if (avatarSvg != null && avatarSvg!.trim().isNotEmpty)
            ClipOval(
              child: SvgPicture.string(
                avatarSvg!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.accentBright,
                    AppColors.navyBand,
                  ],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  roleLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (notificationsRepository != null) ...[
            NotificationsBellButton(
              repository: notificationsRepository!,
              circularStyle: true,
            ),
            const SizedBox(width: 6),
          ],
          _CircleAction(
            tooltip: 'Muat ulang',
            icon: Icons.refresh_rounded,
            backgroundColor: AppColors.surface,
            iconColor: AppColors.textPrimary,
            onPressed: onRefresh,
          ),
          const SizedBox(width: 6),
          _CircleAction(
            tooltip: 'Keluar',
            icon: Icons.logout_rounded,
            backgroundColor: AppColors.darkChip,
            iconColor: Colors.white,
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.tooltip,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
