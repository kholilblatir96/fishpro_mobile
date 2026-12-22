import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persisted authentication session payload.
class StoredSession {
  const StoredSession({
    required this.token,
    required this.refreshToken,
    required this.userId,
    required this.username,
    required this.role,
    required this.profile,
  });

  final String token;
  final String refreshToken;
  final int userId;
  final String username;
  final String role;
  final Map<String, dynamic> profile;

  String? get roleAvatarSvg {
    final ra = profile['role_avatar'];
    if (ra is Map && ra['svg'] is String) {
      final svg = (ra['svg'] as String).trim();
      return svg.isNotEmpty ? svg : null;
    }
    return null;
  }

  StoredSession copyWith({
    String? token,
    String? refreshToken,
    Map<String, dynamic>? profile,
  }) {
    return StoredSession(
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      userId: userId,
      username: username,
      role: role,
      profile: profile ?? this.profile,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'refresh_token': refreshToken,
        'user_id': userId,
        'username': username,
        'role': role,
        'profile': profile,
      };

  factory StoredSession.fromJson(Map<String, dynamic> json) {
    return StoredSession(
      token: json['token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? '',
      profile: (json['profile'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

/// Abstract storage contract so tests can swap out secure storage cleanly.
abstract class SessionStorage {
  Future<StoredSession?> readSession();
  Future<void> saveSession(StoredSession session);
  Future<void> clearSession();
}

/// Production [SessionStorage] backed by [FlutterSecureStorage].
class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'fishpro_auth_session_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<StoredSession?> readSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final session = StoredSession.fromJson(decoded);
      if (session.token.isEmpty) return null;
      return session;
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  @override
  Future<void> saveSession(StoredSession session) async {
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(session.toJson()),
    );
  }

  @override
  Future<void> clearSession() async {
    await _storage.delete(key: _sessionKey);
  }
}
