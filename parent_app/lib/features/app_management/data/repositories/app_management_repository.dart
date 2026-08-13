import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/installed_app_model.dart';
import '../models/app_restriction_model.dart';

final appManagementRepositoryProvider = Provider<AppManagementRepository>((ref) {
  return AppManagementRepository();
});

class AppManagementRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<InstalledApp>> getInstalledApps(String deviceId) async {
    final data = await _supabase.client
        .from('installed_apps')
        .select()
        .eq('device_id', deviceId)
        .order('app_name');
    return (data as List).map((json) => InstalledApp.fromJson(json)).toList();
  }

  Future<List<AppWithUsage>> getAppsWithUsage(String deviceId) async {
    final apps = await getInstalledApps(deviceId);
    final today = DateTime.now().toIso8601String().split('T')[0];
    final weekAgo = DateTime.now().subtract(const Duration(days: 7))
        .toIso8601String().split('T')[0];

    final usageToday = await _supabase.client
        .from('usage_records')
        .select('package_name, duration_minutes')
        .eq('device_id', deviceId)
        .eq('usage_date', today);

    final usageWeek = await _supabase.client
        .from('usage_records')
        .select('package_name, duration_minutes')
        .eq('device_id', deviceId)
        .gte('usage_date', weekAgo);

    final restrictions = await _supabase.client
        .from('app_restrictions')
        .select()
        .eq('device_id', deviceId);

    final todayMap = <String, int>{};
    for (final u in usageToday) {
      todayMap[u['package_name'] as String] = u['duration_minutes'] as int? ?? 0;
    }
    final weekMap = <String, int>{};
    for (final u in usageWeek) {
      weekMap[u['package_name'] as String] = (weekMap[u['package_name'] as String] ?? 0) + (u['duration_minutes'] as int? ?? 0);
    }

    final restrictionMap = <String, Map<String, dynamic>>{};
    for (final r in restrictions) {
      restrictionMap[r['package_name'] as String] = r;
    }

    return apps.map((app) {
      final restriction = restrictionMap[app.packageName];
      return AppWithUsage(
        app: app,
        usageTodayMinutes: todayMap[app.packageName] ?? 0,
        usageWeekMinutes: weekMap[app.packageName] ?? 0,
        restrictionType: restriction?['restriction_type'] as String?,
        dailyLimitMinutes: restriction?['daily_limit_minutes'] as int?,
      );
    }).toList();
  }

  Future<AppRestriction?> getAppRestriction(String deviceId, String packageName) async {
    final data = await _supabase.client
        .from('app_restrictions')
        .select()
        .eq('device_id', deviceId)
        .eq('package_name', packageName)
        .maybeSingle();
    if (data == null) return null;
    return AppRestriction.fromJson(data);
  }

  Future<void> setAppRestriction(AppRestriction restriction) async {
    final existing = await getAppRestriction(restriction.deviceId, restriction.packageName);
    if (existing?.id != null) {
      await _supabase.client
          .from('app_restrictions')
          .update({...restriction.toJson(), 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', existing!.id!);
    } else {
      await _supabase.client
          .from('app_restrictions')
          .insert(restriction.toJson());
    }
  }

  Future<void> removeAppRestriction(String deviceId, String packageName) async {
    await _supabase.client
        .from('app_restrictions')
        .delete()
        .eq('device_id', deviceId)
        .eq('package_name', packageName);
  }
}
