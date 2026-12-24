import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/app_icons.dart';
import '../../../core/design/app_text_styles.dart';
import '../../../core/design/widgets/app_password_field.dart';
import '../../../core/design/widgets/app_primary_button.dart';
import '../../../core/design/widgets/app_text_field.dart';
import '../../../core/design/widgets/app_text_link.dart';
import '../../../core/design/widgets/app_toast.dart';
import '../../../core/design/widgets/auth_scaffold.dart';
import '../../../core/design/widgets/field_error.dart';
import '../../../core/design/widgets/otp_code_field.dart';
import '../../../core/design/widgets/step_indicator.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/app_router.dart';
import '../data/models/auth_models.dart';
import 'auth_controller.dart';

/// 3-step Forgot Password wizard matching `fishpro_auth.html`:
/// Step 1: Akun -> Step 2: Kode OTP (6 boxes) -> Step 3: Sandi baru.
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
  static const List<String> _stepLabels = ['Akun', 'Kode OTP', 'Sandi baru'];

  final _scrollController = ScrollController();
  final _identifierController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _identifierFocus = FocusNode();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  int _step = 0;
  String _otpCode = '';
  String? _resetToken;
  bool _isSubmitting = false;

  String? _identifierError;
  String? _otpError;
  String? _passwordError;
  String? _confirmError;
  String? _serverError;

  @override
  void dispose() {
    _scrollController.dispose();
    _identifierController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _identifierFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _focusNode(FocusNode node) {
    node.requestFocus();
    final ctx = node.context;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.3, duration: Duration.zero);
    }
  }

  void _goToStep(int target) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = target;
      _serverError = null;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      setState(() {
        _identifierError = 'Isi nama pengguna atau nomor registrasi.';
        _serverError = null;
      });
      _focusNode(_identifierFocus);
      return;
    }

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    setState(() {
      _isSubmitting = true;
      _identifierError = null;
      _serverError = null;
    });

    try {
      await widget.authController.requestPasswordReset(identifier);
      if (!mounted) return;
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: isResend ? 'Kode dikirim ulang' : 'Kode dikirim',
          message: isResend
              ? 'Periksa pesan Anda.'
              : 'Periksa pesan untuk kode OTP.',
        );
      }
      if (!isResend) {
        _goToStep(1);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      final fieldErr = e.fieldErrors['identifier'];
      setState(() {
        _identifierError = fieldErr;
        _serverError = fieldErr == null ? e.message : null;
      });
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Gagal mengirim kode',
          message: fieldErr ?? e.message,
        );
      }
    } catch (_) {
      if (!mounted) return;
      const msg = 'Terjadi kesalahan yang tidak terduga.';
      setState(() => _serverError = msg);
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Gagal mengirim kode',
          message: msg,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCode.length != 6) {
      setState(() {
        _otpError = 'Masukkan kode OTP 6 digit.';
        _serverError = null;
      });
      showAppToastFromContext(
        context,
        type: AppToastType.warning,
        title: 'Kode belum lengkap',
        message: 'Masukkan 6 digit kode OTP terlebih dahulu.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    setState(() {
      _isSubmitting = true;
      _otpError = null;
      _serverError = null;
    });

    try {
      final token = await widget.authController.verifyPasswordResetOtp(
        identifier: _identifierController.text.trim(),
        otp: _otpCode,
      );
      if (!mounted) return;
      _resetToken = token;
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: 'Kode OTP terverifikasi',
          message: 'Silakan buat kata sandi baru Anda.',
        );
      }
      _goToStep(2);
    } on ApiException catch (e) {
      if (!mounted) return;
      final otpErr = e.fieldErrors['otp'];
      setState(() {
        _otpError = otpErr ?? e.message;
        _serverError = null;
      });
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Verifikasi gagal',
          message: otpErr ?? e.message,
        );
      }
    } catch (_) {
      if (!mounted) return;
      const msg = 'Terjadi kesalahan saat memverifikasi OTP.';
      setState(() => _otpError = msg);
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Verifikasi gagal',
          message: msg,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _saveNewPassword() async {
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    String? pErr;
    String? cErr;
    if (newPass.length < 8) {
      pErr = 'Kata sandi minimal 8 karakter.';
    }
    if (confirmPass != newPass) {
      cErr = 'Kata sandi tidak sama. Ketik ulang.';
    }

    setState(() {
      _passwordError = pErr;
      _confirmError = cErr;
      _serverError = null;
    });

    if (pErr != null) {
      _focusNode(_newPasswordFocus);
      return;
    }
    if (cErr != null) {
      _focusNode(_confirmPasswordFocus);
      return;
    }

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    setState(() => _isSubmitting = true);

    try {
      await widget.authController.confirmPasswordResetWithToken(
        identifier: _identifierController.text.trim(),
        newPassword: newPass,
        confirmPassword: confirmPass,
        otp: _otpCode,
        resetToken: _resetToken,
      );
      if (!mounted) return;
      widget.authController.setSuccessNote(
        'Kata sandi diperbarui. Silakan masuk.',
      );
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: 'Kata sandi tersimpan',
          message: 'Silakan masuk dengan kata sandi baru.',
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
        _passwordError = e.fieldErrors['new_password'];
        _confirmError = e.fieldErrors['confirm_password'];
        _serverError = (_passwordError == null && _confirmError == null)
            ? e.message
            : null;
      });
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Gagal menyimpan sandi',
          message: e.message,
        );
      }
    } catch (_) {
      if (!mounted) return;
      const msg = 'Terjadi kesalahan yang tidak terduga.';
      setState(() => _serverError = msg);
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.error,
          title: 'Gagal menyimpan sandi',
          message: msg,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctaLabel = switch (_step) {
      0 => 'Kirim kode OTP',
      1 => 'Verifikasi',
      _ => 'Simpan kata sandi',
    };

    final ctaAction = switch (_step) {
      0 => () => _sendOtp(),
      1 => _verifyOtp,
      _ => _saveNewPassword,
    };

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0 && !_isSubmitting) {
          _goToStep(_step - 1);
        }
      },
      child: AuthScaffold(
        title: _step == 2 ? 'Atur kata sandi baru' : 'Lupa kata sandi?',
        scrollController: _scrollController,
        headerExtra: StepIndicator(
          currentStep: _step + 1,
          totalSteps: 3,
          stepTitle: _stepLabels[_step],
          stepLabels: _stepLabels,
        ),
        primaryAction: AppPrimaryButton(
          label: ctaLabel,
          isLoading: _isSubmitting,
          enabled: !_isSubmitting,
          onPressed: ctaAction,
        ),
        bottomLink: _step == 0
            ? AppTextLink(
                label: 'Kembali ke halaman masuk',
                enabled: !_isSubmitting,
                onTap: () => Navigator.of(context).pop(),
              )
            : AppTextLink(
                label: 'Kembali',
                enabled: !_isSubmitting,
                onTap: () => _goToStep(_step - 1),
              ),
        child: switch (_step) {
          0 => _buildStepAccount(),
          1 => _buildStepOtp(),
          _ => _buildStepNewPassword(),
        },
      ),
    );
  }

  Widget _buildStepAccount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Nama pengguna atau nomor registrasi',
          hintText: 'REG-0412',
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
          onSubmitted: (_) => _sendOtp(),
        ),
        if (_serverError != null) ...[
          const SizedBox(height: 6),
          FieldError(message: _serverError),
        ],
      ],
    );
  }

  Widget _buildStepOtp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Masukkan kode OTP',
          textAlign: TextAlign.center,
          style: AppTextStyles.subtitle,
        ),
        const SizedBox(height: 4),
        const Text(
          '6 digit kode verifikasi',
          textAlign: TextAlign.center,
          style: AppTextStyles.footer,
        ),
        const SizedBox(height: 16),
        OtpCodeField(
          enabled: !_isSubmitting,
          errorText: _otpError,
          onChanged: (val) {
            setState(() {
              _otpCode = val;
              if (_otpError != null) _otpError = null;
            });
          },
        ),
        const SizedBox(height: 12),
        Center(
          child: AppTextLink(
            label: 'Kirim ulang kode',
            enabled: !_isSubmitting,
            onTap: () => _sendOtp(isResend: true),
          ),
        ),
      ],
    );
  }

  Widget _buildStepNewPassword() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          onSubmitted: (_) => _focusNode(_confirmPasswordFocus),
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
          onSubmitted: (_) => _saveNewPassword(),
        ),
        if (_serverError != null) ...[
          const SizedBox(height: 6),
          FieldError(message: _serverError),
        ],
      ],
    );
  }
}
