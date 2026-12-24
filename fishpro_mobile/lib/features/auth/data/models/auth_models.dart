import '../../../../core/storage/session_storage.dart';

/// Supported roles in FishPro Mobile.
enum MobileRole {
  owner('owner', 'Pemilik Kapal'),
  captain('captain', 'Nahkoda');

  const MobileRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Parses an API role string. Returns `null` for non-mobile roles
  /// such as `admin`, `superadmin`, or `regulator`.
  static MobileRole? tryFromApi(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final role in MobileRole.values) {
      if (role.apiValue == normalized) return role;
    }
    return null;
  }
}

/// Request payload for `POST /api/auth/login/`.
class LoginRequest {
  const LoginRequest({
    required this.username,
    required this.password,
    this.rememberMe = true,
  });

  /// Accepts either username or ship registration number.
  final String username;
  final String password;
  final bool rememberMe;

  Map<String, dynamic> toJson() => {
        'username': username.trim(),
        'password': password,
        'remember_me': rememberMe,
      };
}

/// Owner type options accepted by `POST /api/auth/register/`.
enum OwnerType {
  individual('individual', 'Perorangan'),
  company('company', 'Perusahaan');

  const OwnerType(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Request payload for `POST /api/auth/register/`.
class RegisterRequest {
  const RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.passwordConfirm,
    required this.role,
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.shipCode = '',
    this.ownerType = OwnerType.individual,
  });

  final String username;
  final String email;
  final String password;
  final String passwordConfirm;
  final MobileRole role;
  final String fullName;
  final String phone;
  final String address;
  final String shipCode;
  final OwnerType ownerType;

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{
      'username': username.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirm': passwordConfirm,
      'role': role.apiValue,
    };

    if (fullName.trim().isNotEmpty) payload['full_name'] = fullName.trim();
    if (phone.trim().isNotEmpty) payload['phone'] = phone.trim();
    if (address.trim().isNotEmpty) payload['address'] = address.trim();
    if (shipCode.trim().isNotEmpty) payload['ship_code'] = shipCode.trim();
    if (role == MobileRole.owner) {
      payload['owner_type'] = ownerType.apiValue;
    }

    return payload;
  }
}

/// Parsed response from `/api/auth/login/` and `/api/auth/register/`.
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.userId,
    required this.username,
    required this.rawRole,
    required this.roles,
    required this.profile,
  });

  final String token;
  final String refreshToken;
  final int userId;
  final String username;
  final String rawRole;
  final List<String> roles;
  final Map<String, dynamic> profile;

  MobileRole? get mobileRole {
    final primary = MobileRole.tryFromApi(rawRole);
    if (primary != null) return primary;
    for (final r in roles) {
      final candidate = MobileRole.tryFromApi(r);
      if (candidate != null) return candidate;
    }
    return null;
  }

  StoredSession toStoredSession(MobileRole resolvedRole) {
    return StoredSession(
      token: token,
      refreshToken: refreshToken,
      userId: userId,
      username: username,
      role: resolvedRole.apiValue,
      profile: profile,
    );
  }

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final parsedRoles = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList()
        : <String>[];

    final resolvedRawRole = (json['user_as'] as String?) ??
        (json['role'] as String?) ??
        (parsedRoles.isNotEmpty ? parsedRoles.first : '');

    final rawProfile = (json['profile'] as Map<String, dynamic>?) ?? const {};
    final mergedProfile = Map<String, dynamic>.from(rawProfile);
    final roleAvatar = json['role_avatar'];
    if (roleAvatar is Map<String, dynamic>) {
      mergedProfile['role_avatar'] = roleAvatar;
    }

    return AuthResponse(
      token: json['token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      rawRole: resolvedRawRole,
      roles: parsedRoles,
      profile: mergedProfile,
    );
  }
}
