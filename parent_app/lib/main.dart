import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/supabase_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/connectivity_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    Logger.error('FlutterError', details.exception, details.stack);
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

  try {
    await SupabaseService.instance.initialize();
  } catch (e, stack) {
    Logger.error('Supabase init failed', e, stack);
  }
  try {
    await Firebase.initializeApp();
  } catch (e, stack) {
    Logger.error('Firebase init failed', e, stack);
  }
  try {
    await NotificationService().initialize();
  } catch (e, stack) {
    Logger.error('NotificationService init failed', e, stack);
  }
  try {
    await ConnectivityService().initialize();
  } catch (e, stack) {
    Logger.error('ConnectivityService init failed', e, stack);
  }

  Logger.info('Parent App initialized');
  runApp(const ProviderScope(child: FamilyGuardParentApp()));
}

class FamilyGuardParentApp extends ConsumerWidget {
  const FamilyGuardParentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'FamilyGuard Parent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: ref.read(routerProvider),
    );
  }
}
