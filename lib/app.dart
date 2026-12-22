import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/session_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/dashboard/data/dashboard_repository.dart';
import 'features/notifications/data/notifications_repository.dart';

class FishProApp extends StatefulWidget {
  const FishProApp({
    super.key,
    this.sessionStorage,
    this.apiClient,
    this.authController,
    this.dashboardRepository,
    this.notificationsRepository,
  });

  final SessionStorage? sessionStorage;
  final ApiClient? apiClient;
  final AuthController? authController;
  final DashboardRepository? dashboardRepository;
  final NotificationsRepository? notificationsRepository;

  @override
  State<FishProApp> createState() => _FishProAppState();
}

class _FishProAppState extends State<FishProApp> {
  late final SessionStorage _sessionStorage;
  late final ApiClient _apiClient;
  late final AuthController _authController;
  late final DashboardRepository _dashboardRepository;
  late final NotificationsRepository _notificationsRepository;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _sessionStorage = widget.sessionStorage ?? SecureSessionStorage();
    _apiClient = widget.apiClient ?? ApiClient(sessionStorage: _sessionStorage);
    _authController = widget.authController ??
        AuthController(
          authRepository: AuthRepository(
            apiClient: _apiClient,
            sessionStorage: _sessionStorage,
          ),
        );
    _dashboardRepository = widget.dashboardRepository ??
        DashboardRepository(apiClient: _apiClient);
    _notificationsRepository = widget.notificationsRepository ??
        NotificationsRepository(apiClient: _apiClient);

    _router = AppRouter.create(
      authController: _authController,
      dashboardRepository: _dashboardRepository,
      notificationsRepository: _notificationsRepository,
    );

    _apiClient.onSessionExpired = _authController.handleSessionExpired;
    _authController.initialize();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FishPro Mobile',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
