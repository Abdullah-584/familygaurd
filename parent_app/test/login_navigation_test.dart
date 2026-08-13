// Verifies that a successful sign-in actually navigates to the home screen.
//
// Regression test: the router used to capture the auth state once at startup
// (stale redirect), so after a successful login the redirect bounced the user
// straight back to /login and the app appeared to "do nothing".

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:parent_app/main.dart';
import 'package:parent_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:parent_app/features/auth/data/models/user_model.dart';
import 'package:parent_app/features/auth/data/repositories/auth_repository.dart';

/// Auth repository that never touches the network or Supabase.
class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(AuthRemoteDataSource());

  @override
  Future<UserModel> login(String email, String password) async {
    return UserModel(
      id: 'test-parent-id',
      email: email,
      displayName: 'Test Parent',
      role: 'parent',
    );
  }

  @override
  Future<UserModel?> getCurrentUser() async => null;

  @override
  Stream<supabase.AuthState> get authState => const Stream.empty();
}

void main() {
  testWidgets('sign in navigates from login to home', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const FamilyGuardParentApp(),
      ),
    );

    // Splash branding renders first; without a session the app lands on login.
    expect(find.text('FamilyGuard'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    // Enter valid credentials and submit.
    await tester.enterText(find.byType(TextFormField).at(0), 'parent@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // The user should be on the home screen, not stuck on login.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
  });
}
