import 'package:flutter/material.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/widgets/app_primary_button.dart';
import '../../../core/design/widgets/app_text_field.dart';
import '../../../core/design/widgets/app_text_link.dart';
import '../../../core/design/widgets/auth_scaffold.dart';
import '../../../core/design/widgets/field_error.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import 'auth_controller.dart';
import 'reset_password_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _scrollController = ScrollController();
  final _identifierController = TextEditingController();
  final _identifierFocus = FocusNode();

  bool _isSubmitting = false;
  String? _identifierError;
  String? _serverError;

  @override
  void dispose() {
    _scrollController.dispose();
    _identifierController.dispose();
    _identifierFocus.dispose();
    super.dispose();
  }

  void _focusIdentifier() {
    _identifierFocus.requestFocus();
    final ctx = _identifierFocus.context;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.3, duration: Duration.zero);
    }
  }

  Future<void> _submit() async {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      setState(() {
        _identifierError = 'Isi nama pengguna atau nomor registrasi.';
        _serverError = null;
      });
      _focusIdentifier();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _identifierError = null;
      _serverError = null;
    });

    try {
      final result =
          await widget.authController.requestPasswordReset(identifier);
      if (!mounted) return;
      final note = result['message'] as String?;

      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
          reverseTransitionDuration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => ResetPasswordPage(
            authController: widget.authController,
            identifier: identifier,
            initialNote: note,
          ),
          transitionsBuilder: (context, animation, _, child) =>
              AppRouter.buildCurtainTransition(context, animation, child),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _identifierError = e.fieldErrors['identifier'];
        _serverError = _identifierError == null ? e.message : null;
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
      title: 'Lupa kata sandi?',
      scrollController: _scrollController,
      primaryAction: AppPrimaryButton(
        label: 'Kirim tautan atur ulang',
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
              label: 'Nama pengguna atau nomor registrasi',
              hintText: 'REG-0412 atau admin_kkp',
              leadingIcon: AppIcons.user,
              controller: _identifierController,
              focusNode: _identifierFocus,
              enabled: !_isSubmitting,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.username],
              errorText: _identifierError,
              onChanged: (_) {
                if (_identifierError != null) {
                  setState(() => _identifierError = null);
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
