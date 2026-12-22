import 'dart:math' as math;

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

class _AppTextFieldState extends State<AppTextField>
    with SingleTickerProviderStateMixin {
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;
  late final AnimationController _shakeController;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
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
    final hadError =
        oldWidget.errorText != null && oldWidget.errorText!.isNotEmpty;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    if (!hadError && hasError && !MediaQuery.disableAnimationsOf(context)) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
    }
  }

  Widget _buildLabel() {
    final starIdx = widget.label.indexOf('*');
    if (starIdx == -1) {
      return Text(widget.label, style: AppTextStyles.label);
    }
    final before = widget.label.substring(0, starIdx);
    final after = widget.label.substring(starIdx + 1);
    return Text.rich(
      TextSpan(
        style: AppTextStyles.label,
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: '*',
            style: AppTextStyles.label.copyWith(color: AppColors.error),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? AppColors.error
        : _hasFocus
            ? AppColors.accent
            : AppColors.border;

    final boxShadows = hasError
        ? [
            BoxShadow(
              color: AppColors.error.withValues(alpha: 0.16),
              blurRadius: 0,
              spreadRadius: 3,
            ),
          ]
        : _hasFocus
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
        _buildLabel(),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            final t = _shakeController.value;
            final dx = (t > 0 && t < 1)
                ? math.sin(t * math.pi * 3) * 6 * (1 - t)
                : 0.0;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Semantics(
            textField: true,
            label: widget.label,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: hasError ? const Color(0xFFFEF3F2) : AppColors.fieldFill,
                borderRadius: BorderRadius.circular(
                  widget.maxLines > 1 ? 22 : AppRadius.field,
                ),
                border: Border.all(
                  color: hasError || _hasFocus
                      ? borderColor
                      : AppColors.border.withValues(alpha: 0.5),
                  width: hasError ? 1.3 : 1,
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
                          color: hasError
                              ? AppColors.error
                              : AppColors.textSecondary,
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
                        cursorColor: hasError ? AppColors.error : AppColors.accent,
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
                    if (hasError && widget.suffix == null)
                      const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 19,
                          color: AppColors.error,
                        ),
                      )
                    else if (widget.suffix != null)
                      widget.suffix!
                    else
                      const SizedBox(width: 14),
                  ],
                ),
              ),
            ),
          ),
        ),
        FieldError(message: widget.errorText),
      ],
    );
  }
}
