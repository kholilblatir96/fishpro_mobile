import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/widgets/app_checkbox.dart';
import '../../../core/design/widgets/app_password_field.dart';
import '../../../core/design/widgets/app_primary_button.dart';
import '../../../core/design/widgets/app_text_field.dart';
import '../../../core/design/widgets/app_text_link.dart';
import '../../../core/design/widgets/app_toast.dart';
import '../../../core/design/widgets/auth_scaffold.dart';
import '../../../core/design/widgets/field_error.dart';
import '../../../core/design/app_text_styles.dart';
import '../../../core/router/app_router.dart';
import '../data/models/auth_models.dart';
import 'auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.authController,
    this.onForgotPassword,
  });

  final AuthController authController;
  final VoidCallback? onForgotPassword;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _scrollController = ScrollController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _rememberMe = true;
  String? _localUsernameError;
  String? _localPasswordError;

  @override
  void dispose() {
    _scrollController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _focusAndEnsureVisible(FocusNode node) {
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.3,
        duration: Duration.zero,
      );
    }
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    String? uErr;
    String? pErr;
    if (username.isEmpty) {
      uErr = 'Isi nama pengguna atau nomor registrasi.';
    }
    if (password.isEmpty) {
      pErr = 'Isi kata sandi.';
    }

    setState(() {
      _localUsernameError = uErr;
      _localPasswordError = pErr;
    });

    if (uErr != null) {
      _focusAndEnsureVisible(_usernameFocus);
      return;
    }
    if (pErr != null) {
      _focusAndEnsureVisible(_passwordFocus);
      return;
    }

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final ok = await widget.authController.login(
      LoginRequest(
        username: username,
        password: password,
        rememberMe: _rememberMe,
      ),
    );
    if (overlay != null && overlay.mounted) {
      if (ok) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: 'Berhasil masuk',
          message: 'Selamat datang kembali di FishPro.',
        );
      } else {
        final msg = widget.authController.errorMessage;
        if (msg != null && msg.isNotEmpty) {
          showAppToast(
            overlay,
            type: AppToastType.error,
            title: 'Gagal masuk',
            message: msg,
          );
        }
      }
    }
  }

  void _openForgotPassword() {
    if (widget.onForgotPassword != null) {
      widget.onForgotPassword!();
      return;
    }
    widget.authController.clearError();
    context.push(AppRoutes.forgotPassword);
  }

  void _openRegister() {
    widget.authController.clearError();
    context.push(AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.authController,
      builder: (context, _) {
        final isSubmitting = widget.authController.isSubmitting;
        final serverError = widget.authController.errorMessage;
        final fieldErrors = widget.authController.fieldErrors;
        final successNote = widget.authController.successNote;

        final usernameError = _localUsernameError ?? fieldErrors['username'];
        final passwordError = _localPasswordError ?? fieldErrors['password'];
        final generalError = (usernameError == null && passwordError == null)
            ? serverError
            : null;

        return AuthScaffold(
          title: 'Masuk ke FishPro',
          scrollController: _scrollController,
          formNote: successNote,
          onPasswordHelpTap: isSubmitting ? null : _openForgotPassword,
          primaryAction: AppPrimaryButton(
            label: 'Masuk',
            isLoading: isSubmitting,
            enabled: !isSubmitting,
            onPressed: _submit,
          ),
          bottomLink: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Belum punya akun? ',
                style: AppTextStyles.body,
              ),
              AppTextLink(
                label: 'Daftar sekarang',
                enabled: !isSubmitting,
                onTap: _openRegister,
              ),
            ],
          ),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Nama pengguna atau nomor registrasi',
                  hintText: 'REG-0412 atau admin_kkp',
                  leadingIcon: AppIcons.user,
                  controller: _usernameController,
                  focusNode: _usernameFocus,
                  enabled: !isSubmitting,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  errorText: usernameError,
                  onChanged: (_) {
                    if (_localUsernameError != null) {
                      setState(() => _localUsernameError = null);
                    }
                  },
                  onSubmitted: (_) => _focusAndEnsureVisible(_passwordFocus),
                ),
                const SizedBox(height: 16),
                AppPasswordField(
                  label: 'Kata sandi',
                  hintText: 'Masukkan kata sandi',
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  enabled: !isSubmitting,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  errorText: passwordError,
                  onChanged: (_) {
                    if (_localPasswordError != null) {
                      setState(() => _localPasswordError = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                ),
                if (generalError != null) ...[
                  const SizedBox(height: 6),
                  FieldError(message: generalError),
                ],
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stackVertically =
                        constraints.maxWidth < 340 || textScale > 1.15;

                    final checkbox = AppCheckbox(
                      value: _rememberMe,
                      enabled: !isSubmitting,
                      label: 'Ingat saya selama 30 hari',
                      onChanged: (val) => setState(() => _rememberMe = val),
                    );
                    final forgotLink = AppTextLink(
                      label: 'Lupa kata sandi?',
                      enabled: !isSubmitting,
                      onTap: _openForgotPassword,
                    );

                    if (stackVertically) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          checkbox,
                          Align(
                            alignment: Alignment.centerRight,
                            child: forgotLink,
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: checkbox),
                        const SizedBox(width: 8),
                        forgotLink,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
