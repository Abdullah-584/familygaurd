import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/enrollment/presentation/screens/splash_screen.dart';
import 'features/enrollment/presentation/screens/enrollment_screen.dart';
import 'features/enrollment/presentation/screens/pair_device_screen.dart';
import 'features/enrollment/presentation/screens/permission_setup_screen.dart';
import 'features/enrollment/presentation/screens/enrollment_success_screen.dart';
import 'features/device_management/presentation/screens/managed_status_screen.dart';
import 'features/app_restrictions/presentation/screens/access_request_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/settings/presentation/screens/device_info_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const ChildSplashScreen()),
      GoRoute(path: '/enrollment', builder: (_, __) => const EnrollmentScreen()),
      GoRoute(path: '/pair', builder: (_, __) => const PairDeviceScreen()),
      GoRoute(path: '/permissions', builder: (_, __) => const PermissionSetupScreen()),
      GoRoute(path: '/success', builder: (_, __) => const EnrollmentSuccessScreen()),
      GoRoute(path: '/status', builder: (_, __) => const ManagedStatusScreen()),
      GoRoute(
        path: '/access-request',
        builder: (_, state) => ChildAccessRequestScreen(
          appName: state.extra as String?,
        ),
      ),
      GoRoute(path: '/settings', builder: (_, __) => const ChildSettingsScreen()),
      GoRoute(path: '/device-info', builder: (_, __) => const DeviceInfoScreen()),
    ],
  );
});

class FamilyGuardChildApp extends ConsumerWidget {
  const FamilyGuardChildApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'FamilyGuard Child',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: ref.read(routerProvider),
    );
  }
}
