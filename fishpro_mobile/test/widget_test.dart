import 'package:fishpro_mobile/app.dart';
import 'package:fishpro_mobile/core/network/api_client.dart';
import 'package:fishpro_mobile/core/network/api_exception.dart';
import 'package:fishpro_mobile/core/storage/session_storage.dart';
import 'package:fishpro_mobile/features/auth/data/auth_repository.dart';
import 'package:fishpro_mobile/features/auth/data/models/auth_models.dart';
import 'package:fishpro_mobile/features/auth/presentation/auth_controller.dart';
import 'package:fishpro_mobile/features/dashboard/data/dashboard_repository.dart';
import 'package:fishpro_mobile/features/dashboard/data/models/captain_dashboard_model.dart';
import 'package:fishpro_mobile/features/dashboard/data/models/catch_history_model.dart';
import 'package:fishpro_mobile/features/dashboard/data/models/owner_dashboard_model.dart';
import 'package:fishpro_mobile/features/dashboard/presentation/widgets/catches_tab_view.dart';
import 'package:fishpro_mobile/features/notifications/data/models/notification_model.dart';
import 'package:fishpro_mobile/features/notifications/data/notifications_repository.dart';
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

  @override
  Future<Map<String, dynamic>> requestPasswordReset(String identifier) async {
    return {
      'success': true,
      'message': 'Kode OTP 6 digit telah kami kirim.',
    };
  }

  @override
  Future<String> verifyPasswordResetOtp({
    required String identifier,
    required String otp,
  }) async {
    return 'fake-reset-token';
  }

  @override
  Future<void> confirmPasswordReset({
    required String identifier,
    required String newPassword,
    required String confirmPassword,
    String? otp,
    String? resetToken,
  }) async {}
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

  @override
  Future<CatchHistoryPage?> fetchCatchHistoryPage({int page = 1}) async =>
      null;
}

class FakeNotificationsRepository extends NotificationsRepository {
  FakeNotificationsRepository()
      : super(apiClient: ApiClient(sessionStorage: InMemorySessionStorage()));

  List<AppNotification> _items = [
    const AppNotification(
      id: 1,
      title: 'Tangkapan baru masuk',
      message: 'KM Nusantara 01 baru bongkar 420 kg Tuna Sirip Kuning.',
      category: 'catch',
      severity: 'success',
      actionUrl: '/owner/fleet',
      isRead: false,
      createdAt: '2026-12-05T10:00:00Z',
    ),
  ];

  @override
  Future<NotificationFeed> fetchNotifications({
    bool unreadOnly = false,
    int limit = 25,
  }) async {
    final unread = _items.where((i) => !i.isRead).length;
    final list =
        unreadOnly ? _items.where((i) => !i.isRead).toList() : _items;
    return NotificationFeed(unreadCount: unread, items: list);
  }

  @override
  Future<int> markAsRead(int id) async {
    _items =
        _items.map((i) => i.id == id ? i.copyWith(isRead: true) : i).toList();
    return _items.where((i) => !i.isRead).length;
  }

  @override
  Future<void> markAllAsRead() async {
    _items = _items.map((i) => i.copyWith(isRead: true)).toList();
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

  testWidgets('Login flow validates, rejects non-mobile roles, and routes owner & captain',
      (WidgetTester tester) async {
    final storage = InMemorySessionStorage();
    final authRepo = FakeAuthRepository(sessionStorage: storage);
    final authController = AuthController(authRepository: authRepo);
    final dashboardRepo = FakeDashboardRepository();
    final notificationsRepo = FakeNotificationsRepository();

    await tester.pumpWidget(
      FishProApp(
        sessionStorage: storage,
        authController: authController,
        dashboardRepository: dashboardRepo,
        notificationsRepository: notificationsRepo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FishPro'), findsOneWidget);

    // Validate empty submit
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(
      find.text('Isi nama pengguna atau nomor registrasi.'),
      findsOneWidget,
    );

    // 1. Attempt login as admin -> rejected
    authRepo.roleToReturn = 'admin';
    await tester.enterText(find.byType(TextField).at(0), 'admin01');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Dashboard Web'), findsWidgets);

    // 2. Login as owner -> OwnerDashboardPage
    authRepo.roleToReturn = 'owner';
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Pemilik Kapal'), findsOneWidget);
    expect(find.text('PT Bahari Jaya'), findsOneWidget);
    expect(find.text('KM Nusantara 01'), findsOneWidget);
    expect(find.text('Tangkapan Terbaru'), findsOneWidget);

    // 3. Logout via Pengaturan -> returns to LoginPage
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Keluar'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FishPro'), findsOneWidget);

    // 4. Login as captain -> CaptainDashboardPage
    authRepo.roleToReturn = 'captain';
    await tester.enterText(find.byType(TextField).at(0), 'REG-0412');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Nahkoda'), findsOneWidget);
    expect(find.text('KM Nusantara 01'), findsOneWidget);
    expect(find.textContaining('Tuna Sirip Kuning'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Register 3-step wizard validates per step and preserves state',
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

    await tester.tap(find.text('Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun FishPro'), findsOneWidget);
    expect(find.text('Peran'), findsOneWidget);
    expect(find.text('Data diri'), findsOneWidget);
    expect(find.text('Kata sandi'), findsOneWidget);
    expect(find.text('Daftar sebagai *'), findsOneWidget);
    expect(find.text('Pemilik kapal'), findsOneWidget);
    expect(find.text('Nahkoda'), findsOneWidget);
    expect(find.text('Tipe pemilik *'), findsNothing);
    expect(find.text('Admin'), findsNothing);

    // Lanjut ditahan sebelum peran dipilih
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar sebagai *'), findsOneWidget);

    // Pilih Pemilik kapal -> Tipe pemilik muncul
    await tester.tap(find.text('Pemilik kapal'));
    await tester.pumpAndSettle();
    expect(find.text('Tipe pemilik *'), findsOneWidget);

    // Step 1 -> Step 2
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Username *'), findsOneWidget);

    // Step 2 validation blocks advancing when empty
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Username wajib diisi.'), findsOneWidget);

    // Fill required Step 2 fields
    await tester.enterText(find.byType(TextField).at(0), 'owner_baru');
    await tester.enterText(find.byType(TextField).at(1), 'owner@fishpro.id');
    await tester.enterText(find.byType(TextField).at(4), 'REG-0412');

    // Go back to Step 1 and return to Step 2 -> state preserved
    await tester.ensureVisible(find.text('Kembali'));
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar sebagai *'), findsOneWidget);

    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('owner_baru'), findsOneWidget);

    // Step 2 -> Step 3
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('Forgot and Reset Password flow returns to Login with FormNote',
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

    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    expect(find.text('Lupa kata sandi?'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'REG-0412');
    await tester.tap(find.text('Kirim kode OTP'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Masukkan kode OTP'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '123456');
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Atur kata sandi baru'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'rahasia123');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.tap(find.text('Simpan kata sandi'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke FishPro'), findsOneWidget);
    expect(
      find.text('Kata sandi diperbarui. Silakan masuk.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Login renders cleanly at 360dp width with 1.3 text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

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

    expect(find.text('Masuk ke FishPro'), findsOneWidget);
  });

  testWidgets('Owner dashboard notification bell navigates to page and marks read',
      (WidgetTester tester) async {
    final storage = InMemorySessionStorage();
    final authRepo = FakeAuthRepository(sessionStorage: storage);
    final authController = AuthController(authRepository: authRepo);
    final notificationsRepo = FakeNotificationsRepository();

    await tester.pumpWidget(
      FishProApp(
        sessionStorage: storage,
        authController: authController,
        dashboardRepository: FakeDashboardRepository(),
        notificationsRepository: notificationsRepo,
      ),
    );
    await tester.pumpAndSettle();

    authRepo.roleToReturn = 'owner';
    await tester.enterText(find.byType(TextField).at(0), 'owner01');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Notifikasi'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi'), findsWidgets);
    expect(find.text('1 belum dibaca'), findsOneWidget);
    expect(find.text('Tangkapan baru masuk'), findsOneWidget);

    await tester.tap(find.text('Tandai dibaca'));
    await tester.pumpAndSettle();

    expect(find.text('Semua sudah dibaca'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('CatchesTabView paginates results and opens catch detail card',
      (WidgetTester tester) async {
    final entries = [
      for (var i = 1; i <= 7; i++)
        CatchHistoryEntry(
          catchId: i,
          species: 'Ikan Tuna #$i',
          quantity: 100.0 + i,
          unit: 'kg',
          pnbp: 500000.0,
          date: '2026-12-0${i.clamp(1, 9)}',
          sealStatus: 'Terverifikasi',
          shipName: 'KM Maritim',
          shipReg: 'REG-9999',
          catchType: 'pelagic',
          wppName: 'WPP 712',
          latitude: -6.1234,
          longitude: 106.7891,
          notes: 'Mutu prima batch $i',
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CatchesTabView(
            entries: entries,
            showShipFilter: true,
            pageSize: 5,
            onRefresh: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('7 laporan'), findsOneWidget);
    expect(find.text('Ikan Tuna #1'), findsOneWidget);
    expect(find.text('Ikan Tuna #6'), findsNothing);
    expect(find.text('Halaman 1 dari 2'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Halaman berikutnya'));
    await tester.tap(find.byTooltip('Halaman berikutnya'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman 2 dari 2'), findsOneWidget);
    expect(find.text('Ikan Tuna #6'), findsOneWidget);
    expect(find.text('Ikan Tuna #1'), findsNothing);

    await tester.tap(find.text('Ikan Tuna #6'));
    await tester.pumpAndSettle();

    expect(find.text('WPP 712'), findsOneWidget);
    expect(find.text('-6.1234, 106.7891'), findsOneWidget);
    expect(find.text('Mutu prima batch 6'), findsOneWidget);

    await tester.ensureVisible(find.text('Tutup'));
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    expect(find.text('Mutu prima batch 6'), findsNothing);
  });
}
