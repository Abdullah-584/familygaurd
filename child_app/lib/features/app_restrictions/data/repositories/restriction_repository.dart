import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';
import '../models/restriction_model.dart';

final restrictionRepositoryProvider = Provider<RestrictionRepository>((ref) {
  return RestrictionRepository();
});

class RestrictionRepository {
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;

  Future<List<RestrictionModel>> getRestrictions() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return [];
    try {
      final data = await _supabase.client
          .from('app_restrictions')
          .select()
          .eq('device_id', deviceId)
          .eq('enabled', true);
      return (data as List).map((json) => RestrictionModel.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> isAppBlocked(String packageName) async {
    final restrictions = await getRestrictions();
    return restrictions.any((r) =>
        r.packageName == packageName &&
        r.restrictionType == 'block' &&
        r.enabled);
  }
}
