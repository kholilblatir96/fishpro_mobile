import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/storage/session_storage.dart';
import 'models/auth_models.dart';

/// Repository handling authentication against `fco-b` (`/api/auth/`).
class AuthRepository {
  AuthRepository({
    required this._apiClient,
    required this._sessionStorage,
  });

  final ApiClient _apiClient;
  final SessionStorage _sessionStorage;

  /// Restores a previously saved session if it belongs to `owner` or `captain`.
  Future<StoredSession?> restoreSession() async {
    final session = await _sessionStorage.readSession();
    if (session == null) return null;

    if (MobileRole.tryFromApi(session.role) == null) {
      await _sessionStorage.clearSession();
      return null;
    }
    return session;
  }

  /// Authenticates a user and ensures only `owner` or `captain` can enter mobile.
  Future<StoredSession> login(LoginRequest request) async {
    final json = await _apiClient.postMap(
      '/auth/login/',
      data: request.toJson(),
    );
    final auth = AuthResponse.fromJson(json);
    return _validateAndPersist(auth);
  }

  /// Registers a new `owner` or `captain` account and persists the session.
  Future<StoredSession> register(RegisterRequest request) async {
    final json = await _apiClient.postMap(
      '/auth/register/',
      data: request.toJson(),
    );
    final auth = AuthResponse.fromJson(json);
    return _validateAndPersist(auth);
  }

  Future<StoredSession> _validateAndPersist(AuthResponse auth) async {
    final mobileRole = auth.mobileRole;
    if (mobileRole == null) {
      await _sessionStorage.clearSession();
      final roleName = auth.rawRole.isEmpty ? 'akun ini' : auth.rawRole;
      throw ApiException(
        statusCode: 403,
        message:
            'Akses untuk peran "$roleName" hanya tersedia di Dashboard Web. '
            'Aplikasi mobile khusus untuk Pemilik Kapal dan Nahkoda.',
      );
    }

    if (auth.token.isEmpty) {
      throw const ApiException(
        message: 'Token autentikasi tidak diterima dari server.',
      );
    }

    final session = auth.toStoredSession(mobileRole);
    await _sessionStorage.saveSession(session);
    return session;
  }

  /// Updates authenticated user's profile via `PATCH /api/auth/profile/`
  /// and persists the refreshed profile locally.
  Future<StoredSession> updateProfile(Map<String, dynamic> payload) async {
    final json = await _apiClient.patchMap('/auth/profile/', data: payload);
    final current = await _sessionStorage.readSession();
    if (current == null) {
      throw const ApiException(
        statusCode: 401,
        message: 'Sesi Anda telah berakhir. Silakan login kembali.',
      );
    }

    final rawProfile = json['profile'];
    final nextProfile = Map<String, dynamic>.from(current.profile);
    if (rawProfile is Map<String, dynamic>) {
      nextProfile.addAll(rawProfile);
    }
    if (json['role_avatar'] is Map<String, dynamic>) {
      nextProfile['role_avatar'] = json['role_avatar'];
    }

    final updated = current.copyWith(profile: nextProfile);
    await _sessionStorage.saveSession(updated);
    return updated;
  }

  /// Logs out from backend (best-effort) and clears local session storage.
  Future<void> logout() async {
    try {
      await _apiClient.postMap('/auth/logout/');
    } catch (_) {
      // Always clear local session even if server token already expired/offline.
    } finally {
      await _sessionStorage.clearSession();
    }
  }

  /// Step 1 of password reset wizard (`POST /api/auth/reset-password/request/`).
  Future<Map<String, dynamic>> requestPasswordReset(String identifier) {
    return _apiClient.postMap(
      '/auth/reset-password/request/',
      data: {'identifier': identifier.trim()},
    );
  }

  /// Step 2 of password reset wizard (`POST /api/auth/reset-password/verify/`).
  Future<String> verifyPasswordResetOtp({
    required String identifier,
    required String otp,
  }) async {
    final json = await _apiClient.postMap(
      '/auth/reset-password/verify/',
      data: {
        'identifier': identifier.trim(),
        'otp': otp.trim(),
      },
    );
    return json['reset_token'] as String? ?? '';
  }

  /// Step 3 of password reset wizard (`POST /api/auth/reset-password/confirm/`).
  Future<void> confirmPasswordReset({
    required String identifier,
    required String newPassword,
    required String confirmPassword,
    String? otp,
    String? resetToken,
  }) async {
    await _apiClient.postMap(
      '/auth/reset-password/confirm/',
      data: {
        'identifier': identifier.trim(),
        'new_password': newPassword,
        'confirm_password': confirmPassword,
        if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
        if (resetToken != null && resetToken.isNotEmpty)
          'reset_token': resetToken,
      },
    );
  }
}
