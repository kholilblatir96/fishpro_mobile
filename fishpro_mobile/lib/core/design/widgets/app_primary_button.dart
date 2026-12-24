import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';

/// Full-width primary button (52px, radius 12, zero shadow, zero ripple).
/// Shows `"Memeriksa…"` without a spinner when [isLoading] is true.
class AppPrimaryButton extends StatefulWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;

  @override
  State<AppPrimaryButton> createState() => _AppPrimaryButtonState();
}

class _AppPrimaryButtonState extends State<AppPrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive =
        widget.enabled && !widget.isLoading && widget.onPressed != null;
    final bgColor = _isPressed && isInteractive
        ? AppColors.accentPressed
        : AppColors.accent;
    final displayLabel = widget.isLoading ? 'Memeriksa…' : widget.label;

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: displayLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isInteractive
            ? (_) => setState(() => _isPressed = true)
            : null,
        onTapUp: isInteractive
            ? (_) => setState(() => _isPressed = false)
            : null,
        onTapCancel: isInteractive
            ? () => setState(() => _isPressed = false)
            : null,
        onTap: isInteractive ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _isPressed && isInteractive ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: Opacity(
            opacity: isInteractive ? 1.0 : 0.75,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              height: AppSpacing.buttonHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
              child: widget.isLoading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          displayLabel,
                          style: AppTextStyles.button,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    )
                  : Text(
                      displayLabel,
                      style: AppTextStyles.button,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
