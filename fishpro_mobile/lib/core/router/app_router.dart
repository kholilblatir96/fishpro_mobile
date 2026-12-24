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
import '../theme/theme_controller.dart';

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

  static const Color _curtainColor = Color(0xFF0E1F4D);

  /// Exact port of `mobileCurtain` from `fishpro/src/index.css`:
  /// 600ms navy curtain (`#0E1F4D`) sliding from bottom (`100%`) -> full screen
  /// (`42%-58%`, swapping page underneath at `50%`) -> top (`-100%`).
  static Widget buildCurtainTransition(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        if (t <= 0.0) return const SizedBox.shrink();
        if (t >= 1.0) return child;

        const curve = Cubic(0.4, 0.0, 0.2, 1.0);
        final double curtainY;
        if (t < 0.42) {
          final p = curve.transform(t / 0.42);
          curtainY = 1.0 - p;
        } else if (t <= 0.58) {
          curtainY = 0.0;
        } else {
          final p = curve.transform((t - 0.58) / 0.42);
          curtainY = -p;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            if (t >= 0.5) child,
            FractionalTranslation(
              translation: Offset(0, curtainY),
              child: const ColoredBox(color: _curtainColor),
            ),
          ],
        );
      },
    );
  }

  static CustomTransitionPage<void> _curtainPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
      reverseTransitionDuration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 600),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          buildCurtainTransition(context, animation, child),
    );
  }

  static GoRouter create({
    required AuthController authController,
    required DashboardRepository dashboardRepository,
    required NotificationsRepository notificationsRepository,
    ThemeController? themeController,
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
          pageBuilder: (context, state) => _curtainPage(
            context,
            state,
            LoginPage(authController: authController),
          ),
        ),
        GoRoute(
          path: AppRoutes.register,
          pageBuilder: (context, state) => _curtainPage(
            context,
            state,
            RegisterPage(
              authController: authController,
              onPasswordHelp: () => context.push(AppRoutes.forgotPassword),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          pageBuilder: (context, state) => _curtainPage(
            context,
            state,
            ForgotPasswordPage(authController: authController),
          ),
        ),
        GoRoute(
          path: AppRoutes.owner,
          builder: (context, state) => OwnerDashboardPage(
            authController: authController,
            dashboardRepository: dashboardRepository,
            notificationsRepository: notificationsRepository,
            themeController: themeController,
          ),
        ),
        GoRoute(
          path: AppRoutes.captain,
          builder: (context, state) => CaptainDashboardPage(
            authController: authController,
            dashboardRepository: dashboardRepository,
            notificationsRepository: notificationsRepository,
            themeController: themeController,
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => Scaffold(
            backgroundColor: context.pageBg,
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
