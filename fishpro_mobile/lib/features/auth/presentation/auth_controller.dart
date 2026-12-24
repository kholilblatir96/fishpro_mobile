import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/session_storage.dart';
import '../data/auth_repository.dart';
import '../data/models/auth_models.dart';

enum AuthStatus {
  checking,
  unauthenticated,
  authenticated,
}

/// Manages authentication state and transitions across the app.
class AuthController extends ChangeNotifier {
  AuthController({required this._authRepository});

  final AuthRepository _authRepository;

  AuthStatus _status = AuthStatus.checking;
  StoredSession? _session;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successNote;
  Map<String, String> _fieldErrors = const {};

  AuthStatus get status => _status;
  StoredSession? get session => _session;
  MobileRole? get role => MobileRole.tryFromApi(_session?.role);
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get successNote => _successNote;
  Map<String, String> get fieldErrors => _fieldErrors;

  /// Checks persisted token on app startup.
  Future<void> initialize() async {
    _status = AuthStatus.checking;
    notifyListeners();

    final restored = await _authRepository.restoreSession();
    if (restored != null) {
      _session = restored;
      _status = AuthStatus.authenticated;
    } else {
      _session = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(LoginRequest request) async {
    return _runAuthAction(() => _authRepository.login(request));
  }

  Future<bool> register(RegisterRequest request) async {
    return _runAuthAction(() => _authRepository.register(request));
  }

  Future<String?> updateProfile(Map<String, dynamic> payload) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      final updated = await _authRepository.updateProfile(payload);
      _session = updated;
      return null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _fieldErrors = e.fieldErrors;
      return e.message;
    } catch (_) {
      const msg = 'Gagal memperbarui profil. Coba lagi nanti.';
      _errorMessage = msg;
      return msg;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<StoredSession> Function() action) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();

    try {
      final session = await action();
      _session = session;
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _fieldErrors = e.fieldErrors;
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan yang tidak terduga.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isSubmitting = true;
    notifyListeners();
    await _authRepository.logout();
    _session = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    _fieldErrors = const {};
    _isSubmitting = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> requestPasswordReset(String identifier) {
    return _authRepository.requestPasswordReset(identifier);
  }

  Future<String> verifyPasswordResetOtp({
    required String identifier,
    required String otp,
  }) {
    return _authRepository.verifyPasswordResetOtp(
      identifier: identifier,
      otp: otp,
    );
  }

  Future<void> confirmPasswordResetWithToken({
    required String identifier,
    required String newPassword,
    required String confirmPassword,
    String? otp,
    String? resetToken,
  }) {
    return _authRepository.confirmPasswordReset(
      identifier: identifier,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
      otp: otp,
      resetToken: resetToken,
    );
  }

  Future<void> completePasswordReset({
    required String identifier,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final resetToken = await _authRepository.verifyPasswordResetOtp(
      identifier: identifier,
      otp: otp,
    );
    await _authRepository.confirmPasswordReset(
      identifier: identifier,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
      otp: otp,
      resetToken: resetToken,
    );
  }

  void handleSessionExpired() {
    _session = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = 'Sesi Anda telah berakhir. Silakan login kembali.';
    _fieldErrors = const {};
    notifyListeners();
  }

  void setSuccessNote(String? note) {
    _successNote = note;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && _fieldErrors.isEmpty && _successNote == null) {
      return;
    }
    _errorMessage = null;
    _fieldErrors = const {};
    _successNote = null;
    notifyListeners();
  }
}
