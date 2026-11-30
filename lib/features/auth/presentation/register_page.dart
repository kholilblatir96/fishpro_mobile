import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../data/models/auth_models.dart';
import 'auth_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _shipCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  int _currentStep = 0;
  MobileRole _selectedRole = MobileRole.owner;
  OwnerType _ownerType = OwnerType.individual;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  static const _stepTitles = [
    'Peran & Akun',
    'Profil & Kapal',
    'Keamanan Akun',
  ];

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _shipCodeController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  void _nextStep() {
    widget.authController.clearError();
    if (_currentStep == 0) {
      if (!(_step1FormKey.currentState?.validate() ?? false)) return;
      setState(() => _currentStep = 1);
      return;
    }
    if (_currentStep == 1) {
      if (!(_step2FormKey.currentState?.validate() ?? false)) return;
      setState(() => _currentStep = 2);
    }
  }

  void _previousStep() {
    if (_currentStep == 0) return;
    widget.authController.clearError();
    setState(() => _currentStep -= 1);
  }

  int? _stepForFieldErrors(Map<String, String> fieldErrors) {
    const step1Fields = {'username', 'email', 'role'};
    const step2Fields = {
      'full_name',
      'phone',
      'owner_type',
      'ship_code',
      'address',
    };

    for (final key in fieldErrors.keys) {
      if (step1Fields.contains(key)) return 0;
      if (step2Fields.contains(key)) return 1;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_step3FormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final success = await widget.authController.register(
      RegisterRequest(
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        passwordConfirm: _passwordConfirmController.text,
        role: _selectedRole,
        fullName: _fullNameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        shipCode: _shipCodeController.text,
        ownerType: _ownerType,
      ),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      return;
    }

    final targetStep = _stepForFieldErrors(widget.authController.fieldErrors);
    if (targetStep != null && targetStep != _currentStep) {
      setState(() => _currentStep = targetStep);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.authController,
      builder: (context, _) {
        final isSubmitting = widget.authController.isSubmitting;
        final errorMessage = widget.authController.errorMessage;
        final fieldErrors = widget.authController.fieldErrors;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Akun Baru'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    _WizardHeader(
                      currentStep: _currentStep,
                      titles: _stepTitles,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (errorMessage != null) ...[
                              _ErrorBox(message: errorMessage),
                              const SizedBox(height: 16),
                            ],
                            IndexedStack(
                              index: _currentStep,
                              children: [
                                _buildStep1(isSubmitting, fieldErrors),
                                _buildStep2(isSubmitting, fieldErrors),
                                _buildStep3(isSubmitting, fieldErrors),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    _WizardBottomBar(
                      currentStep: _currentStep,
                      totalSteps: _stepTitles.length,
                      isSubmitting: isSubmitting,
                      onBack: _previousStep,
                      onNext: _nextStep,
                      onSubmit: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep1(bool isSubmitting, Map<String, String> fieldErrors) {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pilih Peran Anda',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.deepSea,
                ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<MobileRole>(
            segments: const [
              ButtonSegment(
                value: MobileRole.owner,
                label: Text('Pemilik Kapal'),
                icon: Icon(Icons.business_center_outlined),
              ),
              ButtonSegment(
                value: MobileRole.captain,
                label: Text('Nahkoda'),
                icon: Icon(Icons.directions_boat_outlined),
              ),
            ],
            selected: {_selectedRole},
            onSelectionChanged: isSubmitting
                ? null
                : (selection) {
                    setState(() => _selectedRole = selection.first);
                  },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _usernameController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Username *',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              errorText: fieldErrors['username'],
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Username wajib diisi.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            enabled: !isSubmitting,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _nextStep(),
            decoration: InputDecoration(
              labelText: 'Email *',
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: fieldErrors['email'],
            ),
            validator: (value) {
              final trimmed = value?.trim() ?? '';
              if (trimmed.isEmpty) {
                return 'Email wajib diisi.';
              }
              if (!trimmed.contains('@') || !trimmed.contains('.')) {
                return 'Format email tidak valid.';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStep2(bool isSubmitting, Map<String, String> fieldErrors) {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _fullNameController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Nama Lengkap',
              prefixIcon: const Icon(Icons.badge_outlined),
              errorText: fieldErrors['full_name'],
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phoneController,
            enabled: !isSubmitting,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Nomor Telepon',
              prefixIcon: const Icon(Icons.phone_outlined),
              errorText: fieldErrors['phone'],
            ),
          ),
          const SizedBox(height: 14),
          if (_selectedRole == MobileRole.owner) ...[
            DropdownButtonFormField<OwnerType>(
              initialValue: _ownerType,
              decoration: const InputDecoration(
                labelText: 'Tipe Pemilik',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              items: OwnerType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type.label),
                    ),
                  )
                  .toList(),
              onChanged: isSubmitting
                  ? null
                  : (val) {
                      if (val != null) {
                        setState(() => _ownerType = val);
                      }
                    },
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _shipCodeController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'No. Registrasi Kapal (Opsional)',
              hintText: 'Contoh: REG-0412',
              prefixIcon: const Icon(Icons.confirmation_number_outlined),
              errorText: fieldErrors['ship_code'],
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _addressController,
            enabled: !isSubmitting,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Alamat (Opsional)',
              prefixIcon: const Icon(Icons.location_on_outlined),
              errorText: fieldErrors['address'],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3(bool isSubmitting, Map<String, String> fieldErrors) {
    return Form(
      key: _step3FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryOcean.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryOcean.withValues(alpha: 0.16),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.primaryOcean,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Mendaftar sebagai ${_selectedRole.label} (@${_usernameController.text.trim()})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.deepSea,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _passwordController,
            enabled: !isSubmitting,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Kata Sandi *',
              helperText: 'Minimal 8 karakter',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              errorText: fieldErrors['password'],
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.length < 8) {
                return 'Kata sandi minimal 8 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordConfirmController,
            enabled: !isSubmitting,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Konfirmasi Kata Sandi *',
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              errorText: fieldErrors['password_confirm'],
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscureConfirm = !_obscureConfirm);
                },
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Konfirmasi kata sandi wajib diisi.';
              }
              if (value != _passwordController.text) {
                return 'Konfirmasi kata sandi tidak cocok.';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

class _WizardHeader extends StatelessWidget {
  const _WizardHeader({
    required this.currentStep,
    required this.titles,
  });

  final int currentStep;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(titles.length, (index) {
              final isActive = index == currentStep;
              final isCompleted = index < currentStep;
              final circleColor = isCompleted
                  ? AppTheme.safeGreen
                  : isActive
                      ? AppTheme.primaryOcean
                      : Colors.blueGrey.shade200;

              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                      child: isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? Colors.white
                                    : Colors.blueGrey.shade700,
                              ),
                            ),
                    ),
                    if (index < titles.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppTheme.safeGreen
                                : Colors.blueGrey.shade100,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'Langkah ${currentStep + 1} dari ${titles.length}: ${titles[currentStep]}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.deepSea,
            ),
          ),
        ],
      ),
    );
  }
}

class _WizardBottomBar extends StatelessWidget {
  const _WizardBottomBar({
    required this.currentStep,
    required this.totalSteps,
    required this.isSubmitting,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
  });

  final int currentStep;
  final int totalSteps;
  final bool isSubmitting;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isLastStep = currentStep == totalSteps - 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.blueGrey.shade100)),
      ),
      child: Row(
        children: [
          if (currentStep > 0) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: isSubmitting ? null : onBack,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Kembali'),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: isSubmitting ? null : (isLastStep ? onSubmit : onNext),
              child: isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(isLastStep ? 'Buat Akun' : 'Lanjut'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.criticalRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.criticalRed.withValues(alpha: 0.35)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: AppTheme.criticalRed,
          fontSize: 13.5,
        ),
      ),
    );
  }
}
