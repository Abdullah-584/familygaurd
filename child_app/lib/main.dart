import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/supabase_service.dart';
import 'core/storage/encrypted_preferences.dart';
import 'core/sync/sync_manager.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrint('FlutterError: ${details.exception}');
  };
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Something went wrong', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(details.exception.toString(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  };

  runZonedGuarded(() async {
    try {
      await SupabaseService().initialize();
    } catch (e) {
      debugPrint('Supabase init failed: $e');
    }
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase init failed: $e');
    }
    // Start enforcement + sync if this device is already paired.
    try {
      final enrolled = await EncryptedPreferences.instance.isEnrolled;
      if (enrolled == true) {
        SyncManager.instance.start();
      }
    } catch (e) {
      debugPrint('Failed to start sync manager: $e');
    }
    runApp(const ProviderScope(child: FamilyGuardChildApp()));
  }, (error, stack) {
    debugPrint('Zone error: $error');
  });
}
