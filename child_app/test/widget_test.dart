// FamilyGuard Child App - smoke tests.
//
// These tests verify the core UI renders without requiring a live
// Supabase backend, native plugins, or network access.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:child_app/features/enrollment/presentation/screens/enrollment_screen.dart';
import 'package:child_app/features/enrollment/presentation/widgets/pairing_code_input.dart';

void main() {
  testWidgets('Enrollment screen renders welcome and pairing CTA', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: EnrollmentScreen()),
      ),
    );

    expect(find.text('Welcome to FamilyGuard'), findsOneWidget);
    expect(find.text('Pair with Parent'), findsOneWidget);
    expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
  });

  testWidgets('Pairing code input accepts an 8-character code', (WidgetTester tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: PairingCodeInput(controller: controller))),
    );

    await tester.enterText(find.byType(TextField), 'ABC123XY');
    await tester.pump();
    expect(controller.text, 'ABC123XY');
    expect(tester.takeException(), isNull);
  });
}
