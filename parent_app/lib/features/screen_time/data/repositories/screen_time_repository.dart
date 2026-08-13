import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/usage_record_model.dart';

final screenTimeRepositoryProvider = Provider<ScreenTimeRepository>((ref) {
  return ScreenTimeRepository();
});

class ScreenTimeRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<UsageRecord>> getUsageByDateRange(String deviceId, DateTime start, DateTime end) async {
    final data = await _supabase.client
        .from('usage_records')
        .select()
        .eq('device_id', deviceId)
        .gte('usage_date', start.toIso8601String().split('T')[0])
        .lte('usage_date', end.toIso8601String().split('T')[0])
        .order('usage_date', ascending: false);
    return (data as List).map((json) => UsageRecord.fromJson(json)).toList();
  }

  Future<Map<String, int>> getDailyUsage(String deviceId, DateTime date) async {
    final data = await _supabase.client
        .from('usage_records')
        .select('package_name, duration_minutes')
        .eq('device_id', deviceId)
        .eq('usage_date', date.toIso8601String().split('T')[0]);
    
    final map = <String, int>{};
    for (final item in data) {
      final pkg = item['package_name'] as String;
      map[pkg] = (map[pkg] ?? 0) + (item['duration_minutes'] as int? ?? 0);
    }
    return map;
  }

  Future<int> getTotalScreenTime(String deviceId, DateTime start, DateTime end) async {
    final data = await _supabase.client
        .from('usage_records')
        .select('duration_minutes')
        .eq('device_id', deviceId)
        .gte('usage_date', start.toIso8601String().split('T')[0])
        .lte('usage_date', end.toIso8601String().split('T')[0]);
    
    return data.fold<int>(0, (sum, item) => sum + (item['duration_minutes'] as int? ?? 0));
  }
}
