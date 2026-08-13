import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';

final deviceManagementRepositoryProvider = Provider<DeviceManagementRepository>((ref) {
  return DeviceManagementRepository();
});

class DeviceManagementRepository {
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;

  Future<Map<String, dynamic>?> getDeviceInfo() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return null;
    try {
      return await _supabase.client
          .from('devices')
          .select()
          .eq('id', deviceId)
          .single();
    } catch (_) {
      return null;
    }
  }

  Future<void> updateOnlineStatus() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return;
    try {
      await _supabase.client
          .from('devices')
          .update({'is_online': true, 'last_seen_at': DateTime.now().toIso8601String()})
          .eq('id', deviceId);
    } catch (_) {}
  }
}
