// FamilyGuard Parent App - smoke tests.
//
// These tests verify the core UI renders and the initial routing flow works
// without requiring a live Supabase backend or network access.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:parent_app/core/utils/validators.dart';
import 'package:parent_app/features/auth/domain/providers/auth_provider.dart';
import 'package:parent_app/features/auth/presentation/screens/splash_screen.dart';

/// Auth notifier that never touches Supabase, used to keep tests hermetic.
class _UnauthenticatedAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState(status: AuthStatus.unauthenticated);
}

void main() {
  testWidgets('Splash renders branding then routes to login when signed out', (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
        GoRoute(path: '/login', builder: (_, __) => const Scaffold(body: Text('Login Screen'))),
        GoRoute(path: '/home', builder: (_, __) => const Scaffold(body: Text('Home Screen'))),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith(_UnauthenticatedAuthNotifier.new)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    // Splash branding is visible immediately.
    expect(find.text('FamilyGuard'), findsOneWidget);
    expect(find.text('Parental Control'), findsOneWidget);
    expect(find.byIcon(Icons.family_restroom_rounded), findsOneWidget);

    // Advance past the 2s splash delay; a signed-out user lands on login.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Login Screen'), findsOneWidget);
  });

  group('Validators', () {
    test('accepts a valid email', () {
      expect(Validators.email('parent@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('validates password strength', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('password123'), isNull);
    });
  });
}
