import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class SettingsRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    await _supabase.client.from('profiles').update(data).eq('id', userId);
  }

  Future<void> deleteAccount(String userId) async {
    await _supabase.client.from('profiles').delete().eq('id', userId);
    await _supabase.auth.admin.deleteUser(userId);
  }
}
