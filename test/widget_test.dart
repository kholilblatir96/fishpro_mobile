import 'package:fishpro_mobile/app.dart';
import 'package:fishpro_mobile/core/network/api_client.dart';
import 'package:fishpro_mobile/core/network/api_exception.dart';
import 'package:fishpro_mobile/core/storage/session_storage.dart';
import 'package:fishpro_mobile/features/auth/data/auth_repository.dart';
import 'package:fishpro_mobile/features/auth/data/models/auth_models.dart';
import 'package:fishpro_mobile/features/auth/presentation/auth_controller.dart';
import 'package:fishpro_mobile/features/dashboard/data/dashboard_repository.dart';
import 'package:fishpro_mobile/features/dashboard/data/models/captain_dashboard_model.dart';
import 'package:fishpro_mobile/features/dashboard/data/models/owner_dashboard_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemorySessionStorage implements SessionStorage {
  StoredSession? _session;

  @override
  Future<void> clearSession() async {
    _session = null;
  }

  @override
  Future<StoredSession?> readSession() async => _session;

  @override
  Future<void> saveSession(StoredSession session) async {
    _session = session;
  }
}

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({required super.sessionStorage})
      : super(apiClient: ApiClient(sessionStorage: sessionStorage));

  String roleToReturn = 'owner';

  @override
  Future<StoredSession> login(LoginRequest request) async {
    final resolved = MobileRole.tryFromApi(roleToReturn);
    if (resolved == null) {
      throw ApiException(
        statusCode: 403,
        message:
            'Akses untuk peran "$roleToReturn" hanya tersedia di Dashboard Web. '
            'Aplikasi mobile khusus untuk Pemilik Kapal dan Nahkoda.',
      );
    }
    return StoredSession(
      token: 'fake-token',
      refreshToken: 'fake-refresh',
      userId: 1,
      username: request.username,
      role: resolved.apiValue,
      profile: const {},
    );
  }

  @override
  Future<StoredSession> register(RegisterRequest request) async {
    return StoredSession(
      token: 'fake-reg-token',
      refreshToken: 'fake-reg-refresh',
      userId: 2,
      username: request.username,
      role: request.role.apiValue,
      profile: const {},
    );
  }

  @override
  Future<void> logout() async {}
}

class FakeDashboardRepository extends DashboardRepository {
  FakeDashboardRepository()
      : super(apiClient: ApiClient(sessionStorage: InMemorySessionStorage()));

  @override
  Future<OwnerDashboardData> fetchOwnerDashboard() async {
    return OwnerDashboardData.fromJson({
      'owner': {'id': 1, 'name': 'PT Bahari Jaya'},
      'kpi': {
        'ships_count': 2,
        'active_ships_count': 2,
        'unassigned_captains_count': 0,
        'catches_count': 5,
        'total_volume_kg': 1250.5,
        'total_pnbp': 1125000,
        'average_quota_pct': 72,
        'quota_radar': {'safe': 2, 'warning': 0, 'critical': 0},
      },
      'fleet': [
        {
          'id': 10,
          'name': 'KM Nusantara 01',
          'registration_number': 'REG-0412',
          'captain_name': 'Kapten Budi',
          'active': true,
          'has_quota': true,
          'quota_percentage': 72,
          'remaining_quota_kg': 7200,
          'total_quota_kg': 10000,
        },
      ],
      'recent_landings': const [],
    });
  }

  @override
  Future<CaptainDashboardData> fetchCaptainDashboard() async {
    return CaptainDashboardData.fromJson({
      'ship': {
        'id': 10,
        'name': 'KM Nusantara 01',
        'registration_number': 'REG-0412',
        'gross_tonnage': 30.0,
        'home_port': 'Pelabuhan Muara Baru',
        'active': true,
      },
      'quota': {
        'year': 2026,
        'total_quota_kg': 10000.0,
        'used_quota_kg': 2800.0,
        'remaining_quota_kg': 7200.0,
        'quota_percentage': 72.0,
      },
      'catches_summary': {
        'total_landings_count': 3,
        'total_volume_kg': 2800.0,
        'total_pnbp': 2520000.0,
      },
      'recent_catches': [
        {
          'date': '2026-11-28T08:00:00Z',
          'species': 'Tuna Sirip Kuning',
          'quantity': 450.0,
          'unit': 'kg',
          'pnbp': 405000.0,
          'seal_status': 'Terverifikasi',
        },
      ],
      'seal_verification': {'status': 'Terverifikasi'},
    });
  }
}

void main() {
  test('MobileRole.tryFromApi only accepts owner and captain', () {
    expect(MobileRole.tryFromApi('owner'), MobileRole.owner);
    expect(MobileRole.tryFromApi('CAPTAIN'), MobileRole.captain);
    expect(MobileRole.tryFromApi('admin'), isNull);
    expect(MobileRole.tryFromApi('superadmin'), isNull);
    expect(MobileRole.tryFromApi('regulator'), isNull);
    expect(MobileRole.tryFromApi(null), isNull);
  });

  testWidgets('Login flow rejects non-mobile roles and routes owner & captain',
      (WidgetTester tester) async {
    final storage = InMemorySessionStorage();
    final authRepo = FakeAuthRepository(sessionStorage: storage);
    final authController = AuthController(authRepository: authRepo);
    final dashboardRepo = FakeDashboardRepository();

    await tester.pumpWidget(
      FishProApp(
        sessionStorage: storage,
        authController: authController,
        dashboardRepository: dashboardRepo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FishPro'), findsOneWidget);

    // 1. Attempt login as admin -> rejected
    authRepo.roleToReturn = 'admin';
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'admin01',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'password123',
    );
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Dashboard Web'), findsOneWidget);

    // 2. Login as owner -> OwnerDashboardPage
    authRepo.roleToReturn = 'owner';
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Pemilik Kapal'), findsOneWidget);
    expect(find.text('PT Bahari Jaya'), findsOneWidget);
    expect(find.text('KM Nusantara 01'), findsOneWidget);

    // 3. Logout -> returns to LoginPage
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FishPro'), findsOneWidget);

    // 4. Login as captain -> CaptainDashboardPage
    authRepo.roleToReturn = 'captain';
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'REG-0412',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'password123',
    );
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Nahkoda'), findsOneWidget);
    expect(find.text('KM Nusantara 01'), findsOneWidget);
    expect(find.textContaining('Tuna Sirip Kuning'), findsOneWidget);
  });

  testWidgets('Register page only exposes Pemilik Kapal and Nahkoda roles',
      (WidgetTester tester) async {
    final storage = InMemorySessionStorage();
    final authRepo = FakeAuthRepository(sessionStorage: storage);
    final authController = AuthController(authRepository: authRepo);

    await tester.pumpWidget(
      FishProApp(
        sessionStorage: storage,
        authController: authController,
        dashboardRepository: FakeDashboardRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Akun Baru'), findsOneWidget);
    expect(find.text('Langkah 1 dari 3: Peran & Akun'), findsOneWidget);
    expect(find.text('Pemilik Kapal'), findsOneWidget);
    expect(find.text('Nahkoda'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Regulator'), findsNothing);

    // Fill step 1 and advance through wizard
    await tester.enterText(find.byType(TextFormField).at(0), 'owner_baru');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'owner@fishpro.id',
    );
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Langkah 2 dari 3: Profil & Kapal'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Langkah 3 dari 3: Keamanan Akun'), findsOneWidget);
    expect(find.text('Buat Akun'), findsOneWidget);
  });
}
