import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'field_error.dart';

/// Custom 20x20 checkbox with 44px minimum touch row height and multi-line label.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: value,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => onChanged(!value) : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: value ? AppColors.accent : AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.checkbox),
                      border: Border.all(
                        color: value ? AppColors.accent : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: value
                        ? const Icon(
                            LucideIcons.check,
                            size: 14,
                            color: AppColors.background,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyles.body.copyWith(fontSize: 13.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        FieldError(message: errorText),
      ],
    );
  }
}
