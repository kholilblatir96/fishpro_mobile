import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/widgets/app_password_field.dart';
import '../../../core/design/widgets/app_primary_button.dart';
import '../../../core/design/widgets/app_text_field.dart';
import '../../../core/design/widgets/app_text_link.dart';
import '../../../core/design/widgets/app_toast.dart';
import '../../../core/design/widgets/auth_scaffold.dart';
import '../../../core/design/widgets/field_error.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import '../data/models/auth_models.dart';
import 'auth_controller.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({
    super.key,
    required this.authController,
    required this.identifier,
    this.initialNote,
  });

  final AuthController authController;
  final String identifier;
  final String? initialNote;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _scrollController = ScrollController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _otpFocus = FocusNode();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  bool _isSubmitting = false;
  String? _otpError;
  String? _passwordError;
  String? _confirmError;
  String? _serverError;

  @override
  void dispose() {
    _scrollController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _otpFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _focusAndEnsureVisible(FocusNode node) {
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.3, duration: Duration.zero);
    }
  }

  Future<void> _submit() async {
    final otp = _otpController.text.trim();
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    String? oErr;
    String? pErr;
    String? cErr;

    if (otp.length != 6) {
      oErr = 'Masukkan kode OTP 6 digit.';
    }
    if (newPass.length < 8) {
      pErr = 'Kata sandi minimal 8 karakter.';
    }
    if (confirmPass != newPass) {
      cErr = 'Kata sandi tidak sama. Ketik ulang.';
    }

    setState(() {
      _otpError = oErr;
      _passwordError = pErr;
      _confirmError = cErr;
      _serverError = null;
    });

    if (oErr != null) {
      _focusAndEnsureVisible(_otpFocus);
      return;
    }
    if (pErr != null) {
      _focusAndEnsureVisible(_newPasswordFocus);
      return;
    }
    if (cErr != null) {
      _focusAndEnsureVisible(_confirmPasswordFocus);
      return;
    }

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    setState(() => _isSubmitting = true);

    try {
      await widget.authController.completePasswordReset(
        identifier: widget.identifier,
        otp: otp,
        newPassword: newPass,
        confirmPassword: confirmPass,
      );
      if (!mounted) return;
      widget.authController.setSuccessNote(
        'Kata sandi diperbarui. Silakan masuk.',
      );
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: 'Kata sandi diperbarui',
          message: 'Silakan masuk menggunakan kata sandi baru.',
        );
      }
      if (widget.authController.status == AuthStatus.authenticated) {
        final home = widget.authController.role == MobileRole.captain
            ? AppRoutes.captain
            : AppRoutes.owner;
        context.go(home);
      } else {
        context.go(AppRoutes.login);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _otpError = e.fieldErrors['otp'];
        _passwordError = e.fieldErrors['new_password'];
        _confirmError = e.fieldErrors['confirm_password'];
        _serverError =
            (_otpError == null && _passwordError == null && _confirmError == null)
                ? e.message
                : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _serverError = 'Terjadi kesalahan yang tidak terduga.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Atur kata sandi baru',
      scrollController: _scrollController,
      formNote: widget.initialNote,
      primaryAction: AppPrimaryButton(
        label: 'Simpan kata sandi',
        isLoading: _isSubmitting,
        enabled: !_isSubmitting,
        onPressed: _submit,
      ),
      bottomLink: AppTextLink(
        label: 'Kembali ke halaman masuk',
        enabled: !_isSubmitting,
        onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Kode OTP 6 digit',
              hintText: 'Masukkan 6 digit kode OTP',
              leadingIcon: AppIcons.key,
              controller: _otpController,
              focusNode: _otpFocus,
              enabled: !_isSubmitting,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              errorText: _otpError,
              onChanged: (_) {
                if (_otpError != null) setState(() => _otpError = null);
              },
              onSubmitted: (_) => _focusAndEnsureVisible(_newPasswordFocus),
            ),
            const SizedBox(height: 16),
            AppPasswordField(
              label: 'Kata sandi baru',
              hintText: 'Minimal 8 karakter',
              controller: _newPasswordController,
              focusNode: _newPasswordFocus,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _passwordError,
              onChanged: (_) {
                if (_passwordError != null) {
                  setState(() => _passwordError = null);
                }
              },
              onSubmitted: (_) => _focusAndEnsureVisible(_confirmPasswordFocus),
            ),
            const SizedBox(height: 16),
            AppPasswordField(
              label: 'Ulangi kata sandi baru',
              hintText: 'Ketik ulang kata sandi',
              controller: _confirmPasswordController,
              focusNode: _confirmPasswordFocus,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText: _confirmError,
              onChanged: (_) {
                if (_confirmError != null) {
                  setState(() => _confirmError = null);
                }
              },
              onSubmitted: (_) => _submit(),
            ),
            if (_serverError != null) ...[
              const SizedBox(height: 6),
              FieldError(message: _serverError),
            ],
          ],
        ),
      ),
    );
  }
}
