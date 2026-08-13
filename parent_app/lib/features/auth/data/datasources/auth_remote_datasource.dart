import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<UserModel> signInWithEmail(String email, String password) async {
    final response = await _supabase.auth
        .signInWithPassword(email: email, password: password)
        .timeout(const Duration(seconds: 10));
    final user = response.user;
    if (user == null) throw Exception('Login failed');

    try {
      final profile = await _supabase.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single()
          .timeout(const Duration(seconds: 10));

      return UserModel.fromJson(profile);
    } catch (e) {
      return UserModel(
        id: user.id,
        email: user.email ?? email,
        displayName: user.userMetadata?['display_name'] as String?,
        role: 'parent',
      );
    }
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await _supabase.auth
        .signUp(email: email, password: password)
        .timeout(const Duration(seconds: 10));
    final user = response.user;
    if (user == null) throw Exception('Registration failed');

    final profile = {
      'id': user.id,
      'email': email,
      'display_name': displayName,
      'role': 'parent',
    };

    try {
      await _supabase.client
          .from('profiles')
          .upsert(profile)
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      // Profile creation might fail but user is still signed up
    }
    return UserModel.fromJson(profile);
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth
        .resetPasswordForEmail(email)
        .timeout(const Duration(seconds: 10));
  }

  Future<void> signOut() async {
    await _supabase.signOut();
  }

  Future<UserModel?> getCurrentUser() async {
    final session = _supabase.auth.currentSession;
    if (session == null) return null;

    final user = session.user;

    try {
      final profile = await _supabase.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single()
          .timeout(const Duration(seconds: 10));

      return UserModel.fromJson(profile);
    } catch (e) {
      return UserModel(
        id: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['display_name'] as String?,
        role: 'parent',
      );
    }
  }

  Stream<AuthState> get authState => _supabase.auth.onAuthStateChange;
}
