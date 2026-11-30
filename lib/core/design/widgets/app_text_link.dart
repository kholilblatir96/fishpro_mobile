import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Underlined text link (offset 3) with >= 44px touch height and no ripple.
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.fontSize,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = fontSize ?? AppTextStyles.link.fontSize!;
    final effectiveColor = enabled
        ? AppColors.link
        : AppColors.link.withValues(alpha: 0.55);

    return Semantics(
      link: true,
      enabled: enabled && onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1.0,
            child: Text(
              label,
              style: AppTextStyles.link.copyWith(
                fontSize: effectiveSize,
                color: Colors.transparent,
                shadows: [
                  Shadow(
                    color: effectiveColor,
                    offset: const Offset(0, -3),
                  ),
                ],
                decoration: TextDecoration.underline,
                decorationColor: effectiveColor,
                decorationThickness: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
