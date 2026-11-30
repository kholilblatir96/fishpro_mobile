import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_colors.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'app_option_card.dart';
import 'field_error.dart';

class AppSelectOption<T> {
  const AppSelectOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Custom select field opening a custom bottom sheet instead of DropdownButton.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.leadingIcon,
    this.hintText,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final IconData? leadingIcon;
  final String? hintText;
  final String? errorText;
  final bool enabled;

  String? get _selectedLabel {
    for (final opt in options) {
      if (opt.value == value) return opt.label;
    }
    return null;
  }

  Future<void> _openSheet(BuildContext context) async {
    if (!enabled) return;
    FocusScope.of(context).unfocus();

    final picked = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheetTop),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 14),
                ...options.map(
                  (opt) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppOptionCard(
                      label: opt.label,
                      selected: opt.value == value,
                      onTap: () => Navigator.of(ctx).pop(opt.value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedText = _selectedLabel;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '$label, ${selectedText ?? hintText ?? ''}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => _openSheet(context) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.fieldFill,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(
                  color: hasError ? AppColors.error : AppColors.border,
                  width: 1,
                ),
              ),
              child: SizedBox(
                height: AppSpacing.fieldHeight,
                child: Row(
                  children: [
                    if (leadingIcon != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 14, right: 10),
                        child: Icon(
                          leadingIcon,
                          size: AppSpacing.iconSize,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        selectedText ?? hintText ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: selectedText != null
                            ? AppTextStyles.fieldInput
                            : AppTextStyles.fieldHint,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Icon(
                        LucideIcons.chevronDown,
                        size: AppSpacing.iconSize,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        FieldError(message: errorText),
      ],
    );
  }
}
