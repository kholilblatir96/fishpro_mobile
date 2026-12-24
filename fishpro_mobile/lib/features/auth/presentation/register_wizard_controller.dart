import 'package:flutter/material.dart';

import '../data/models/auth_models.dart';

/// Holds all form state across the 3-step registration wizard so user input
/// is preserved when navigating back and forth between steps.
class RegisterWizardController extends ChangeNotifier {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final shipCodeController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();

  final usernameFocus = FocusNode();
  final emailFocus = FocusNode();
  final fullNameFocus = FocusNode();
  final phoneFocus = FocusNode();
  final shipCodeFocus = FocusNode();
  final addressFocus = FocusNode();
  final passwordFocus = FocusNode();
  final passwordConfirmFocus = FocusNode();

  int _currentStep = 0;
  MobileRole? _selectedRole = MobileRole.owner;
  OwnerType _ownerType = OwnerType.individual;
  bool _agreedTerms = false;

  String? roleError;
  String? usernameError;
  String? emailError;
  String? passwordError;
  String? passwordConfirmError;
  String? termsError;

  static const List<String> stepTitles = [
    'Peran',
    'Data diri',
    'Kata sandi',
  ];

  int get currentStep => _currentStep;
  String get currentStepTitle => stepTitles[_currentStep];
  MobileRole? get selectedRole => _selectedRole;
  OwnerType get ownerType => _ownerType;
  bool get agreedTerms => _agreedTerms;

  void selectRole(MobileRole role) {
    _selectedRole = role;
    roleError = null;
    notifyListeners();
  }

  void selectOwnerType(OwnerType type) {
    _ownerType = type;
    notifyListeners();
  }

  void setAgreedTerms(bool value) {
    _agreedTerms = value;
    if (value) termsError = null;
    notifyListeners();
  }

  void clearFieldError(String field) {
    switch (field) {
      case 'username':
        if (usernameError != null) {
          usernameError = null;
          notifyListeners();
        }
      case 'email':
        if (emailError != null) {
          emailError = null;
          notifyListeners();
        }
      case 'password':
        if (passwordError != null) {
          passwordError = null;
          notifyListeners();
        }
      case 'password_confirm':
        if (passwordConfirmError != null) {
          passwordConfirmError = null;
          notifyListeners();
        }
    }
  }

  bool validateStep1() {
    if (_selectedRole == null) {
      roleError = 'Pilih peran Anda.';
      notifyListeners();
      return false;
    }
    roleError = null;
    notifyListeners();
    return true;
  }

  /// Validates Step 2 (`username` and `email` required by `fco-b` serializer).
  /// Returns the first invalid [FocusNode], or `null` if valid.
  FocusNode? validateStep2() {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();

    usernameError = username.isEmpty ? 'Username wajib diisi.' : null;
    if (email.isEmpty) {
      emailError = 'Email wajib diisi.';
    } else if (!email.contains('@') || !email.contains('.')) {
      emailError = 'Format email tidak valid.';
    } else {
      emailError = null;
    }

    notifyListeners();

    if (usernameError != null) return usernameFocus;
    if (emailError != null) return emailFocus;
    return null;
  }

  /// Validates Step 3 (`password`, `passwordConfirm`, and terms checkbox).
  /// Returns the first invalid [FocusNode], or `null` if valid.
  FocusNode? validateStep3() {
    final password = passwordController.text;
    final confirm = passwordConfirmController.text;

    passwordError =
        password.length < 8 ? 'Kata sandi minimal 8 karakter.' : null;
    if (confirm != password) {
      passwordConfirmError = 'Kata sandi tidak sama. Ketik ulang.';
    } else {
      passwordConfirmError = null;
    }
    termsError =
        _agreedTerms ? null : 'Centang persetujuan untuk melanjutkan.';

    notifyListeners();

    if (passwordError != null) return passwordFocus;
    if (passwordConfirmError != null) return passwordConfirmFocus;
    return null;
  }

  bool get hasStep3Errors =>
      passwordError != null ||
      passwordConfirmError != null ||
      termsError != null;

  void goToStep(int step) {
    if (step < 0 || step >= stepTitles.length) return;
    _currentStep = step;
    notifyListeners();
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep -= 1;
      notifyListeners();
    }
  }

  int? stepForServerErrors(Map<String, String> fieldErrors) {
    const step1Fields = {'role'};
    const step2Fields = {
      'username',
      'email',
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

  RegisterRequest buildRequest() {
    return RegisterRequest(
      username: usernameController.text,
      email: emailController.text,
      password: passwordController.text,
      passwordConfirm: passwordConfirmController.text,
      role: _selectedRole ?? MobileRole.owner,
      fullName: fullNameController.text,
      phone: phoneController.text,
      address: addressController.text,
      shipCode: shipCodeController.text,
      ownerType: _ownerType,
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    shipCodeController.dispose();
    addressController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();

    usernameFocus.dispose();
    emailFocus.dispose();
    fullNameFocus.dispose();
    phoneFocus.dispose();
    shipCodeFocus.dispose();
    addressFocus.dispose();
    passwordFocus.dispose();
    passwordConfirmFocus.dispose();
    super.dispose();
  }
}
