import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_icons.dart';
import '../../../core/design/app_text_styles.dart';
import '../../../core/design/widgets/app_checkbox.dart';
import '../../../core/design/widgets/app_option_card.dart';
import '../../../core/design/widgets/app_password_field.dart';
import '../../../core/design/widgets/app_primary_button.dart';
import '../../../core/design/widgets/app_text_field.dart';
import '../../../core/design/widgets/app_text_link.dart';
import '../../../core/design/widgets/app_toast.dart';
import '../../../core/design/widgets/auth_scaffold.dart';
import '../../../core/design/widgets/field_error.dart';
import '../../../core/design/widgets/step_indicator.dart';
import '../data/models/auth_models.dart';
import 'auth_controller.dart';
import 'register_wizard_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    required this.authController,
    this.onPasswordHelp,
  });

  final AuthController authController;
  final VoidCallback? onPasswordHelp;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _scrollController = ScrollController();
  final _titleFocusNode = FocusNode();
  late final RegisterWizardController _wizard;
  bool _rolePicked = false;
  String? _shipCodeError;

  @override
  void initState() {
    super.initState();
    _wizard = RegisterWizardController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _titleFocusNode.dispose();
    _wizard.dispose();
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

  void _onStepChanged(int targetStep) {
    FocusScope.of(context).unfocus();
    _wizard.goToStep(targetStep);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    final stepNum = targetStep + 1;
    final stepName = RegisterWizardController.stepTitles[targetStep];
    SemanticsService.sendAnnouncement(
      View.of(context),
      'Langkah $stepNum dari 3, $stepName',
      TextDirection.ltr,
    );
    _titleFocusNode.requestFocus();
  }

  void _handleNext() {
    widget.authController.clearError();
    if (_wizard.currentStep == 0) {
      if (!_rolePicked || !_wizard.validateStep1()) return;
      _onStepChanged(1);
      return;
    }

    if (_wizard.currentStep == 1) {
      final invalidFocus = _wizard.validateStep2();
      final shipCodeEmpty = _wizard.shipCodeController.text.trim().isEmpty;
      setState(() {
        _shipCodeError =
            shipCodeEmpty ? 'Nomor registrasi kapal wajib diisi.' : null;
      });
      if (invalidFocus != null) {
        _focusAndEnsureVisible(invalidFocus);
        return;
      }
      if (shipCodeEmpty) {
        _focusAndEnsureVisible(_wizard.shipCodeFocus);
        return;
      }
      _onStepChanged(2);
    }
  }

  void _handleBack() {
    if (_wizard.currentStep > 0) {
      widget.authController.clearError();
      _onStepChanged(_wizard.currentStep - 1);
    }
  }

  Future<void> _handleSubmit() async {
    final invalidFocus = _wizard.validateStep3();
    if (invalidFocus != null) {
      _focusAndEnsureVisible(invalidFocus);
      return;
    }
    if (_wizard.hasStep3Errors) return;

    FocusScope.of(context).unfocus();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final success = await widget.authController.register(
      _wizard.buildRequest(),
    );

    if (!mounted) return;

    if (success) {
      if (overlay != null && overlay.mounted) {
        showAppToast(
          overlay,
          type: AppToastType.success,
          title: 'Pendaftaran berhasil',
          message: 'Akun Anda sudah dibuat. Silakan masuk.',
        );
      }
      Navigator.of(context).pop();
      return;
    }

    final errMsg = widget.authController.errorMessage;
    if (errMsg != null && errMsg.isNotEmpty && overlay != null && overlay.mounted) {
      showAppToast(
        overlay,
        type: AppToastType.error,
        title: 'Pendaftaran gagal',
        message: errMsg,
      );
    }

    final targetStep =
        _wizard.stepForServerErrors(widget.authController.fieldErrors);
    if (targetStep != null && targetStep != _wizard.currentStep) {
      _onStepChanged(targetStep);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.authController, _wizard]),
      builder: (context, _) {
        final isSubmitting = widget.authController.isSubmitting;
        final serverError = widget.authController.errorMessage;
        final fieldErrors = widget.authController.fieldErrors;
        final step = _wizard.currentStep;

        return PopScope(
          canPop: step == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && step > 0 && !isSubmitting) {
              _handleBack();
            }
          },
          child: AuthScaffold(
            title: 'Buat akun FishPro',
            titleFocusNode: _titleFocusNode,
            scrollController: _scrollController,
            onPasswordHelpTap: isSubmitting ? null : widget.onPasswordHelp,
            headerExtra: StepIndicator(
              currentStep: step + 1,
              totalSteps: 3,
              stepTitle: _wizard.currentStepTitle,
              stepLabels: RegisterWizardController.stepTitles,
            ),
            primaryAction: AppPrimaryButton(
              label: step == 2 ? 'Daftar' : 'Lanjut',
              isLoading: step == 2 && isSubmitting,
              enabled: !isSubmitting && (step != 0 || _rolePicked),
              onPressed: step == 2 ? _handleSubmit : _handleNext,
            ),
            bottomLink: step == 0
                ? Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: AppTextStyles.body,
                      ),
                      AppTextLink(
                        label: 'Masuk',
                        fontSize: AppTextStyles.body.fontSize,
                        enabled: !isSubmitting,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  )
                : AppTextLink(
                    label: 'Kembali',
                    enabled: !isSubmitting,
                    onTap: _handleBack,
                  ),
            child: AutofillGroup(
              child: switch (step) {
                0 => _buildStep1(isSubmitting),
                1 => _buildStep2(isSubmitting, fieldErrors),
                _ => _buildStep3(isSubmitting, fieldErrors, serverError),
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequiredSubtitle(String title) {
    return Text.rich(
      TextSpan(
        style: AppTextStyles.subtitle,
        children: [
          TextSpan(text: '$title '),
          TextSpan(
            text: '*',
            style: AppTextStyles.subtitle.copyWith(color: AppColors.error),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1(bool isSubmitting) {
    final isOwnerSelected =
        _rolePicked && _wizard.selectedRole == MobileRole.owner;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 400);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildRequiredSubtitle('Daftar sebagai'),
        const SizedBox(height: 12),
        AppOptionCard(
          label: 'Pemilik kapal',
          icon: Icons.person_outline_rounded,
          selected: isOwnerSelected,
          enabled: !isSubmitting,
          onTap: () {
            setState(() => _rolePicked = true);
            _wizard.selectRole(MobileRole.owner);
          },
        ),
        const SizedBox(height: 12),
        AppOptionCard(
          label: 'Nahkoda',
          icon: Icons.directions_boat_filled_rounded,
          selected: _rolePicked && _wizard.selectedRole == MobileRole.captain,
          enabled: !isSubmitting,
          onTap: () {
            setState(() => _rolePicked = true);
            _wizard.selectRole(MobileRole.captain);
          },
        ),
        AnimatedSize(
          duration: animDuration,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: AnimatedOpacity(
            duration: animDuration,
            opacity: isOwnerSelected ? 1.0 : 0.0,
            child: isOwnerSelected
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      _buildRequiredSubtitle('Tipe pemilik'),
                      const SizedBox(height: 12),
                      AppOptionCard(
                        label: 'Perorangan (pribadi)',
                        icon: Icons.person_outline_rounded,
                        selected: _wizard.ownerType == OwnerType.individual,
                        enabled: !isSubmitting,
                        onTap: () =>
                            _wizard.selectOwnerType(OwnerType.individual),
                      ),
                      const SizedBox(height: 12),
                      AppOptionCard(
                        label: 'Perusahaan',
                        icon: Icons.business_rounded,
                        selected: _wizard.ownerType == OwnerType.company,
                        enabled: !isSubmitting,
                        onTap: () => _wizard.selectOwnerType(OwnerType.company),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ),
        FieldError(message: _wizard.roleError),
      ],
    );
  }

  Widget _buildStep2(bool isSubmitting, Map<String, String> fieldErrors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Username *',
          hintText: 'Contoh: nahkoda_01',
          leadingIcon: AppIcons.user,
          controller: _wizard.usernameController,
          focusNode: _wizard.usernameFocus,
          enabled: !isSubmitting,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username],
          errorText: _wizard.usernameError ?? fieldErrors['username'],
          onChanged: (_) => _wizard.clearFieldError('username'),
          onSubmitted: (_) => _focusAndEnsureVisible(_wizard.emailFocus),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Email *',
          hintText: 'nama@email.com',
          leadingIcon: AppIcons.mail,
          controller: _wizard.emailController,
          focusNode: _wizard.emailFocus,
          enabled: !isSubmitting,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: _wizard.emailError ?? fieldErrors['email'],
          onChanged: (_) => _wizard.clearFieldError('email'),
          onSubmitted: (_) => _focusAndEnsureVisible(_wizard.fullNameFocus),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Nama lengkap',
          hintText: 'Nama sesuai identitas',
          leadingIcon: AppIcons.user,
          controller: _wizard.fullNameController,
          focusNode: _wizard.fullNameFocus,
          enabled: !isSubmitting,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: fieldErrors['full_name'],
          onSubmitted: (_) => _focusAndEnsureVisible(_wizard.phoneFocus),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Nomor telepon',
          hintText: '08xxxxxxxxxx',
          leadingIcon: AppIcons.phone,
          controller: _wizard.phoneController,
          focusNode: _wizard.phoneFocus,
          enabled: !isSubmitting,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          errorText: fieldErrors['phone'],
          onSubmitted: (_) => _focusAndEnsureVisible(_wizard.shipCodeFocus),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Nomor registrasi kapal *',
          hintText: 'REG-0412',
          leadingIcon: AppIcons.idCard,
          controller: _wizard.shipCodeController,
          focusNode: _wizard.shipCodeFocus,
          enabled: !isSubmitting,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.next,
          errorText: _shipCodeError ?? fieldErrors['ship_code'],
          onChanged: (_) {
            if (_shipCodeError != null) {
              setState(() => _shipCodeError = null);
            }
          },
          onSubmitted: (_) => _focusAndEnsureVisible(_wizard.addressFocus),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Alamat (opsional)',
          hintText: 'Alamat domisili atau pelabuhan',
          leadingIcon: AppIcons.mapPin,
          controller: _wizard.addressController,
          focusNode: _wizard.addressFocus,
          enabled: !isSubmitting,
          maxLines: 2,
          textInputAction: TextInputAction.done,
          errorText: fieldErrors['address'],
          onSubmitted: (_) => _handleNext(),
        ),
      ],
    );
  }

  Widget _buildStep3(
    bool isSubmitting,
    Map<String, String> fieldErrors,
    String? serverError,
  ) {
    final passwordError = _wizard.passwordError ?? fieldErrors['password'];
    final confirmError =
        _wizard.passwordConfirmError ?? fieldErrors['password_confirm'];
    final generalError = (passwordError == null && confirmError == null)
        ? serverError
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPasswordField(
          label: 'Kata sandi',
          hintText: 'Minimal 8 karakter',
          controller: _wizard.passwordController,
          focusNode: _wizard.passwordFocus,
          enabled: !isSubmitting,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          errorText: passwordError,
          onChanged: (_) => _wizard.clearFieldError('password'),
          onSubmitted: (_) =>
              _focusAndEnsureVisible(_wizard.passwordConfirmFocus),
        ),
        const SizedBox(height: 16),
        AppPasswordField(
          label: 'Ulangi kata sandi',
          hintText: 'Ketik ulang kata sandi',
          controller: _wizard.passwordConfirmController,
          focusNode: _wizard.passwordConfirmFocus,
          enabled: !isSubmitting,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          errorText: confirmError,
          onChanged: (_) => _wizard.clearFieldError('password_confirm'),
          onSubmitted: (_) => _handleSubmit(),
        ),
        const SizedBox(height: 14),
        AppCheckbox(
          value: _wizard.agreedTerms,
          enabled: !isSubmitting,
          label:
              'Data saya benar dan saya setuju dengan ketentuan penggunaan',
          errorText: _wizard.termsError,
          onChanged: _wizard.setAgreedTerms,
        ),
        if (generalError != null) ...[
          const SizedBox(height: 6),
          FieldError(message: generalError),
        ],
      ],
    );
  }
}
