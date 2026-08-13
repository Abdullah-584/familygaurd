import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/api_constants.dart';

class SupabaseService {
  static SupabaseService? _instance;
  SupabaseClient? _client;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  SupabaseClient get client {
    if (_client == null) {
      throw StateError('Supabase not initialized. Call initialize() first.');
    }
    return _client!;
  }

  Future<void> initialize() async {
    await Supabase.initialize(
      url: ApiConstants.supabaseUrl,
      publishableKey: ApiConstants.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  GoTrueClient get auth => client.auth;

  RealtimeClient get realtime => client.realtime;

  SupabaseQueryBuilder Function(String) get from => client.from;

  FunctionsClient get functions => client.functions;

  Future<void> signOut() async {
    await auth.signOut();
  }

  String? get currentUserId => auth.currentUser?.id;
  bool get isAuthenticated => auth.currentUser != null;
}