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
}
