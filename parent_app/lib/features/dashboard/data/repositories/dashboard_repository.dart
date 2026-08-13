import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/dashboard_stats_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

class DashboardRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<DashboardStats> getDashboardStats(String parentId) async {
    final devices = await _supabase.client
        .from('devices')
        .select('id, is_online')
        .eq('parent_id', parentId);

    final deviceIds = devices.map((d) => d['id'] as String).toList();
    if (deviceIds.isEmpty) return DashboardStats();

    final onlineCount = devices.where((d) => d['is_online'] == true).length;

    final today = DateTime.now().toIso8601String().split('T')[0];
    final usage = await _supabase.client
        .from('usage_records')
        .select('duration_minutes, package_name')
        .inFilter('device_id', deviceIds)
        .eq('usage_date', today);

    final totalScreenTime = usage.fold<int>(
        0, (sum, item) => sum + (item['duration_minutes'] as int? ?? 0));

    final appUsage = <String, int>{};
    for (final u in usage) {
      final pkg = u['package_name'] as String? ?? 'unknown';
      appUsage[pkg] = (appUsage[pkg] ?? 0) + (u['duration_minutes'] as int? ?? 0);
    }
    final mostUsed = appUsage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final restrictions = await _supabase.client
        .from('app_restrictions')
        .select('id')
        .inFilter('device_id', deviceIds)
        .eq('enabled', true);

    final schedules = await _supabase.client
        .from('schedules')
        .select('id')
        .inFilter('device_id', deviceIds)
        .eq('enabled', true);

    final requests = await _supabase.client
        .from('access_requests')
        .select('id')
        .inFilter('device_id', deviceIds)
        .eq('status', 'pending');

    return DashboardStats(
      totalScreenTimeMinutes: totalScreenTime,
      mostUsedApp: mostUsed.isNotEmpty ? mostUsed.first.key : 'N/A',
      mostUsedAppMinutes: mostUsed.isNotEmpty ? mostUsed.first.value : 0,
      restrictedAppsCount: restrictions.length,
      activeSchedulesCount: schedules.length,
      devicesCount: deviceIds.length,
      onlineDevicesCount: onlineCount,
      pendingRequestsCount: requests.length,
    );
  }

  Future<List<DailyUsage>> getWeeklyUsage(String parentId) async {
    final devices = await _supabase.client
        .from('devices')
        .select('id')
        .eq('parent_id', parentId);

    final deviceIds = devices.map((d) => d['id'] as String).toList();
    if (deviceIds.isEmpty) return [];

    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7))
        .toIso8601String().split('T')[0];

    final data = await _supabase.client
        .from('usage_records')
        .select('usage_date, duration_minutes')
        .inFilter('device_id', deviceIds)
        .gte('usage_date', sevenDaysAgo)
        .order('usage_date');

    final dailyMap = <String, int>{};
    for (final item in data) {
      final date = item['usage_date'] as String;
      dailyMap[date] = (dailyMap[date] ?? 0) + (item['duration_minutes'] as int? ?? 0);
    }

    return dailyMap.entries.map((e) => DailyUsage(
      date: DateTime.parse(e.key),
      minutes: e.value,
    )).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<AppUsageSummary>> getMostUsedApps(String parentId) async {
    final devices = await _supabase.client
        .from('devices')
        .select('id')
        .eq('parent_id', parentId);

    final deviceIds = devices.map((d) => d['id'] as String).toList();
    if (deviceIds.isEmpty) return [];

    final today = DateTime.now().toIso8601String().split('T')[0];

    final data = await _supabase.client
        .from('usage_records')
        .select('package_name, duration_minutes')
        .inFilter('device_id', deviceIds)
        .eq('usage_date', today);

    final appMap = <String, int>{};
    for (final item in data) {
      final pkg = item['package_name'] as String? ?? 'unknown';
      appMap[pkg] = (appMap[pkg] ?? 0) + (item['duration_minutes'] as int? ?? 0);
    }

    final totalMinutes = appMap.values.fold(0, (a, b) => a + b);
    final sorted = appMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(5).map((e) => AppUsageSummary(
      packageName: e.key,
      appName: e.key,
      durationMinutes: e.value,
      percentage: totalMinutes > 0 ? (e.value / totalMinutes) * 100 : 0,
    )).toList();
  }
}
