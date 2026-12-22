import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_icons.dart';
import '../app_radius.dart';
import '../app_spacing.dart';
import '../app_text_styles.dart';
import 'field_error.dart';

/// Custom FishPro text input with top label, focus ring, leading icon,
/// and accessible [FieldError] below.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.leadingIcon,
    this.errorText,
    this.focusNode,
    this.enabled = true,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.maxLines = 1,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? leadingIcon;
  final String? errorText;
  final FocusNode? focusNode;
  final bool enabled;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
    _hasFocus = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(_onFocusChange);
      _effectiveFocusNode.addListener(_onFocusChange);
      _hasFocus = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? AppColors.error
        : _hasFocus
            ? AppColors.accent
            : AppColors.border;

    final boxShadows = _hasFocus && !hasError
        ? const [
            BoxShadow(
              color: AppColors.focusRing,
              blurRadius: 0,
              spreadRadius: 3,
            ),
          ]
        : const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        Semantics(
          textField: true,
          label: widget.label,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(
                widget.maxLines > 1 ? 22 : AppRadius.field,
              ),
              border: Border.all(
                color: hasError || _hasFocus
                    ? borderColor
                    : AppColors.border.withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: boxShadows,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: widget.maxLines > 1 ? 84 : AppSpacing.fieldHeight,
              ),
              child: Row(
                crossAxisAlignment: widget.maxLines > 1
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (widget.leadingIcon != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: 14,
                        right: 10,
                        top: widget.maxLines > 1 ? 16 : 0,
                      ),
                      child: AppIcon(
                        widget.leadingIcon!,
                        size: AppSpacing.iconSize,
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _effectiveFocusNode,
                      enabled: widget.enabled,
                      obscureText: widget.obscureText,
                      autocorrect: widget.autocorrect,
                      enableSuggestions: widget.enableSuggestions,
                      textCapitalization: widget.textCapitalization,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      autofillHints: widget.autofillHints,
                      maxLines: widget.maxLines,
                      style: AppTextStyles.fieldInput,
                      cursorColor: AppColors.accent,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        hintStyle: AppTextStyles.fieldHint,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: widget.maxLines > 1 ? 14 : 13,
                        ),
                      ),
                    ),
                  ),
                  if (widget.suffix != null)
                    widget.suffix!
                  else
                    const SizedBox(width: 14),
                ],
              ),
            ),
          ),
        ),
        FieldError(message: widget.errorText),
      ],
    );
  }
}
