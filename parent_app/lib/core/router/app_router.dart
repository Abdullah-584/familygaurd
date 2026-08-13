import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/devices/presentation/screens/device_list_screen.dart';
import '../../features/devices/presentation/screens/device_detail_screen.dart';
import '../../features/devices/presentation/screens/add_device_screen.dart';
import '../../features/app_management/presentation/screens/installed_apps_screen.dart';
import '../../features/app_management/presentation/screens/app_detail_screen.dart';
import '../../features/app_management/presentation/screens/app_restriction_screen.dart';
import '../../features/screen_time/presentation/screens/screen_time_analytics_screen.dart';
import '../../features/screen_time/presentation/screens/app_usage_detail_screen.dart';
import '../../features/schedules/presentation/screens/schedule_list_screen.dart';
import '../../features/schedules/presentation/screens/create_schedule_screen.dart';
import '../../features/schedules/presentation/screens/schedule_detail_screen.dart';
import '../../features/focus_mode/presentation/screens/focus_mode_screen.dart';
import '../../features/access_requests/presentation/screens/access_requests_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/account_management_screen.dart';
import '../../features/auth/domain/providers/auth_provider.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever auth state changes. A plain GoRouter would
  // only ever see the auth state captured when it was first created (the
  // router is read once in main.dart), so after a successful login the stale
  // redirect bounced users straight back to /login.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: RouteNames.splash,
    debugLogDiagnostics: false,
    refreshListenable: refresh,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider).isAuthenticated;
      final isSplash = state.matchedLocation == RouteNames.splash;
      final isOnboarding = state.matchedLocation == RouteNames.onboarding;
      final isAuth = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register ||
          state.matchedLocation == RouteNames.forgotPassword;

      if (isSplash) return null;

      if (!isLoggedIn && !isAuth && !isOnboarding) {
        return RouteNames.login;
      }
      if (isLoggedIn && (isAuth || isOnboarding)) {
        return RouteNames.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: RouteNames.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: RouteNames.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: RouteNames.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: RouteNames.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: RouteNames.forgotPassword, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: RouteNames.home,
        builder: (_, __) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'devices',
            builder: (_, __) => const DeviceListScreen(),
            routes: [
              GoRoute(
                path: 'detail/:deviceId',
                builder: (_, state) => DeviceDetailScreen(
                  deviceId: state.pathParameters['deviceId']!,
                ),
                routes: [
                  GoRoute(
                    path: 'apps',
                    builder: (_, state) => InstalledAppsScreen(
                      deviceId: state.pathParameters['deviceId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'detail/:packageName',
                        builder: (_, state) => AppDetailScreen(
                          deviceId: state.pathParameters['deviceId']!,
                          packageName: state.pathParameters['packageName']!,
                        ),
                      ),
                      GoRoute(
                        path: 'restrict/:packageName',
                        builder: (_, state) => AppRestrictionScreen(
                          deviceId: state.pathParameters['deviceId']!,
                          packageName: state.pathParameters['packageName']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(path: 'add', builder: (_, __) => const AddDeviceScreen()),
            ],
          ),
          GoRoute(
            path: 'screen-time',
            builder: (_, __) => const ScreenTimeAnalyticsScreen(),
            routes: [
              GoRoute(
                path: 'app/:packageName',
                builder: (_, state) => AppUsageDetailScreen(
                  packageName: state.pathParameters['packageName']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'schedules',
            builder: (_, __) => const ScheduleListScreen(),
            routes: [
              GoRoute(path: 'create', builder: (_, __) => const CreateScheduleScreen()),
              GoRoute(
                path: 'detail/:scheduleId',
                builder: (_, state) => ScheduleDetailScreen(
                  scheduleId: state.pathParameters['scheduleId']!,
                ),
              ),
            ],
          ),
          GoRoute(path: 'focus-mode', builder: (_, __) => const FocusModeScreen()),
          GoRoute(path: 'access-requests', builder: (_, __) => const AccessRequestsScreen()),
          GoRoute(path: 'notifications', builder: (_, __) => const NotificationsScreen()),
          GoRoute(
            path: 'settings',
            builder: (_, __) => const SettingsScreen(),
            routes: [
              GoRoute(path: 'account', builder: (_, __) => const AccountManagementScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});