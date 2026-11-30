import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import 'app_text_field.dart';

/// Custom password field with 44x44 visibility toggle button.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.focusNode,
    this.enabled = true,
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final FocusNode? focusNode;
  final bool enabled;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final toggleLabel =
        _obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi';

    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      hintText: widget.hintText,
      leadingIcon: LucideIcons.lock,
      errorText: widget.errorText,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      obscureText: _obscure,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      suffix: Semantics(
        button: true,
        label: toggleLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled
              ? () => setState(() => _obscure = !_obscure)
              : null,
          child: SizedBox(
            width: AppSpacing.minTouchTarget,
            height: AppSpacing.minTouchTarget,
            child: Center(
              child: Icon(
                _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                size: AppSpacing.iconSize,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
