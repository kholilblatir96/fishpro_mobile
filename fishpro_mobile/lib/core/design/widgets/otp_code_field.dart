import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../app_text_styles.dart';
import 'field_error.dart';

/// Six-box numeric OTP input supporting auto-advance, backspace navigation,
/// and multi-digit paste.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
    this.onCompleted,
  });

  final ValueChanged<String> onChanged;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  static const int _length = 6;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyFocusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (_) => TextEditingController());
    _focusNodes = List.generate(_length, (_) => FocusNode());
    _keyFocusNodes = List.generate(_length, (_) => FocusNode());
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    for (final n in _keyFocusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _currentCode => _controllers.map((c) => c.text).join();

  void _emit() {
    final code = _currentCode;
    widget.onChanged(code);
    if (code.length == _length) {
      widget.onCompleted?.call(code);
    }
  }

  void _handleInput(int index, String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');

    // Handle paste of multiple digits
    if (digits.length > 1) {
      final start = digits.length >= _length ? 0 : index;
      for (var i = 0; i < digits.length && (start + i) < _length; i++) {
        _controllers[start + i].text = digits[i];
      }
      final nextIndex = (start + digits.length).clamp(0, _length - 1);
      if (start + digits.length >= _length) {
        _focusNodes[_length - 1].unfocus();
      } else {
        _focusNodes[nextIndex].requestFocus();
      }
      _emit();
      return;
    }

    if (digits.isEmpty) {
      _controllers[index].clear();
      _emit();
      return;
    }

    _controllers[index].text = digits;
    _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    if (index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
    }
    _emit();
  }

  KeyEventResult _handleKey(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _length; i++) ...[
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 52),
                  child: Focus(
                    focusNode: _keyFocusNodes[i],
                    onKeyEvent: (_, event) => _handleKey(i, event),
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: hasError
                              ? AppColors.error
                              : _focusNodes[i].hasFocus
                                  ? AppColors.accent
                                  : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 14,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Semantics(
                        label: 'Digit OTP ${i + 1}',
                        child: TextField(
                          controller: _controllers[i],
                          focusNode: _focusNodes[i],
                          enabled: widget.enabled,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          textInputAction: i < _length - 1
                              ? TextInputAction.next
                              : TextInputAction.done,
                          style: AppTextStyles.otp,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            counterText: '',
                          ),
                          onChanged: (val) => _handleInput(i, val),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (i < _length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
        FieldError(message: widget.errorText),
      ],
    );
  }
}
