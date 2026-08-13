import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';
import '../models/usage_model.dart';

final usageRepositoryProvider = Provider<UsageRepository>((ref) {
  return UsageRepository();
});

class UsageRepository {
  final LocalStorageService _storage = LocalStorageService();
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;

  Future<void> cacheUsage(UsageModel usage) async {
    final key = 'pending_usage';
    final existing = await _storage.getString(key);
    final list = existing != null ? jsonDecode(existing) as List : [];
    list.add(usage.toJson());
    await _storage.setString(key, jsonEncode(list));
  }

  Future<void> uploadCachedUsage() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return;

    final cached = await _storage.getString('pending_usage');
    if (cached == null) return;

    final records = jsonDecode(cached) as List;
    if (records.isEmpty) return;

    for (final record in records) {
      try {
        await _supabase.client.from('usage_records').upsert({
          'device_id': deviceId,
          ...record as Map<String, dynamic>,
        }, onConflict: 'device_id, package_name, usage_date');
      } catch (_) {}
    }

    await _storage.remove('pending_usage');
  }
}
