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
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _shipCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  MobileRole _selectedRole = MobileRole.owner;
  OwnerType _ownerType = OwnerType.individual;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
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

    if (success && mounted) {
      Navigator.of(context).pop();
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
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
                                  setState(() {
                                    _selectedRole = selection.first;
                                  });
                                },
                        ),
                        const SizedBox(height: 20),
                        if (errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.criticalRed.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.criticalRed.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              errorMessage,
                              style: const TextStyle(
                                color: AppTheme.criticalRed,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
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
                          textInputAction: TextInputAction.next,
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
                        const SizedBox(height: 14),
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
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Alamat (Opsional)',
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            errorText: fieldErrors['address'],
                          ),
                        ),
                        const SizedBox(height: 14),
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
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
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
                                setState(() {
                                  _obscureConfirm = !_obscureConfirm;
                                });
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
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: isSubmitting ? null : _submit,
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Buat Akun'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
