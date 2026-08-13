import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';

final childSyncRepositoryProvider = Provider<ChildSyncRepository>((ref) {
  return ChildSyncRepository();
});

class ChildSyncRepository {
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;

  Future<bool> syncNow() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return false;
    try {
      await _supabase.client
          .from('devices')
          .update({'is_online': true, 'last_seen_at': DateTime.now().toIso8601String()})
          .eq('id', deviceId);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<DateTime?> getLastSyncTime() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return null;
    try {
      final data = await _supabase.client
          .from('devices')
          .select('last_seen_at')
          .eq('id', deviceId)
          .single();
      final lastSeen = data['last_seen_at'] as String?;
      return lastSeen != null ? DateTime.parse(lastSeen) : null;
    } catch (_) {
      return null;
    }
  }
}
