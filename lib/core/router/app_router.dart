import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/models/auth_models.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/dashboard/data/dashboard_repository.dart';
import '../../features/dashboard/presentation/captain_dashboard_page.dart';
import '../../features/dashboard/presentation/owner_dashboard_page.dart';
import '../../features/dashboard/presentation/widgets/notifications_tab_view.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../design/app_colors.dart';

/// Canonical route paths for FishPro Mobile.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String owner = '/owner';
  static const String captain = '/captain';
  static const String notifications = '/notifications';
}

/// Centralized [GoRouter] configuration reactive to [AuthController].
class AppRouter {
  AppRouter._();

  static GoRouter create({
    required AuthController authController,
    required DashboardRepository dashboardRepository,
    required NotificationsRepository notificationsRepository,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: authController,
      redirect: (context, state) {
        final location = state.matchedLocation;

        switch (authController.status) {
          case AuthStatus.checking:
            return location == AppRoutes.splash ? null : AppRoutes.splash;

          case AuthStatus.unauthenticated:
            const publicRoutes = {
              AppRoutes.login,
              AppRoutes.register,
              AppRoutes.forgotPassword,
            };
            if (publicRoutes.contains(location)) return null;
            return AppRoutes.login;

          case AuthStatus.authenticated:
            final role = authController.role;
            if (role == null) return AppRoutes.login;

            final homeRoute = role == MobileRole.captain
                ? AppRoutes.captain
                : AppRoutes.owner;

            if (location == AppRoutes.splash ||
                location == AppRoutes.login ||
                location == AppRoutes.register) {
              return homeRoute;
            }
            if (location == AppRoutes.owner && role != MobileRole.owner) {
              return homeRoute;
            }
            if (location == AppRoutes.captain && role != MobileRole.captain) {
              return homeRoute;
            }
            return null;
        }
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => LoginPage(
            authController: authController,
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => RegisterPage(
            authController: authController,
            onPasswordHelp: () => context.push(AppRoutes.forgotPassword),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (context, state) => ForgotPasswordPage(
            authController: authController,
          ),
        ),
        GoRoute(
          path: AppRoutes.owner,
          builder: (context, state) => OwnerDashboardPage(
            authController: authController,
            dashboardRepository: dashboardRepository,
            notificationsRepository: notificationsRepository,
          ),
        ),
        GoRoute(
          path: AppRoutes.captain,
          builder: (context, state) => CaptainDashboardPage(
            authController: authController,
            dashboardRepository: dashboardRepository,
            notificationsRepository: notificationsRepository,
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => Scaffold(
            backgroundColor: AppColors.surface,
            body: SafeArea(
              child: NotificationsTabView(
                repository: notificationsRepository,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    final home = authController.role == MobileRole.captain
                        ? AppRoutes.captain
                        : AppRoutes.owner;
                    context.go(home);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
