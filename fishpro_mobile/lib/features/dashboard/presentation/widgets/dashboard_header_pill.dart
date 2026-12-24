import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../../../notifications/presentation/notifications_bell_button.dart';

/// Floating top pill header:
/// circular role avatar + role/name on the left,
/// animated theme toggle + notification bell on the right.
class DashboardHeaderPill extends StatelessWidget {
  const DashboardHeaderPill({
    super.key,
    required this.roleLabel,
    required this.displayName,
    this.avatarSvg,
    this.notificationsRepository,
    this.onNotificationsTap,
    this.themeController,
  });

  final String roleLabel;
  final String displayName;
  final String? avatarSvg;
  final NotificationsRepository? notificationsRepository;
  final VoidCallback? onNotificationsTap;
  final ThemeController? themeController;

  String get _initial {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'F';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: context.cardBg,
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
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: context.fgSecondary,
                  ),
                ),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: context.fgPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (themeController != null) ...[
            _ThemeToggleButton(controller: themeController!),
            const SizedBox(width: 6),
          ],
          if (notificationsRepository != null)
            NotificationsBellButton(
              repository: notificationsRepository!,
              circularStyle: true,
              onTap: onNotificationsTap,
            ),
        ],
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isDark = controller.isDark;
        final reduceMotion = MediaQuery.disableAnimationsOf(context);

        return Tooltip(
          message: isDark ? 'Mode terang' : 'Mode gelap',
          child: Semantics(
            button: true,
            label: isDark ? 'Ubah ke mode terang' : 'Ubah ke mode gelap',
            child: GestureDetector(
              onTap: controller.toggle,
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : context.softPillBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween<double>(begin: 0.75, end: 1.0)
                        .animate(animation),
                    child: ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                  ),
                  child: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    key: ValueKey<bool>(isDark),
                    size: 20,
                    color: isDark
                        ? const Color(0xFFFACC15)
                        : context.fgPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
