import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/schedule_model.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepository();
});

class ScheduleRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<ScheduleModel>> getSchedules(String deviceId) async {
    final data = await _supabase.client
        .from('schedules')
        .select('*, schedule_apps!inner(*)')
        .eq('device_id', deviceId)
        .order('created_at');
    
    return (data as List).map((json) {
      final schedule = ScheduleModel.fromJson(json);
      final apps = (json['schedule_apps'] as List?) ?? [];
      return ScheduleModel(
        id: schedule.id,
        deviceId: schedule.deviceId,
        name: schedule.name,
        startTime: schedule.startTime,
        endTime: schedule.endTime,
        daysOfWeek: schedule.daysOfWeek,
        restrictionAction: schedule.restrictionAction,
        enabled: schedule.enabled,
        packageNames: apps.map((a) => a['package_name'] as String).toList(),
        createdAt: schedule.createdAt,
      );
    }).toList();
  }

  Future<ScheduleModel> createSchedule(ScheduleModel schedule, List<String> packageNames) async {
    final data = await _supabase.client
        .from('schedules')
        .insert(schedule.toJson())
        .select()
        .single();
    
    if (packageNames.isNotEmpty) {
      await _supabase.client.from('schedule_apps').insert(
        packageNames.map((pkg) => {
          'schedule_id': data['id'],
          'package_name': pkg,
        }).toList(),
      );
    }
    
    return ScheduleModel.fromJson(data);
  }

  Future<void> updateSchedule(ScheduleModel schedule, List<String> packageNames) async {
    await _supabase.client
        .from('schedules')
        .update({...schedule.toJson(), 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', schedule.id!);
    
    await _supabase.client
        .from('schedule_apps')
        .delete()
        .eq('schedule_id', schedule.id!);
    
    if (packageNames.isNotEmpty) {
      await _supabase.client.from('schedule_apps').insert(
        packageNames.map((pkg) => {
          'schedule_id': schedule.id,
          'package_name': pkg,
        }).toList(),
      );
    }
  }

  Future<void> deleteSchedule(String scheduleId) async {
    await _supabase.client.from('schedule_apps').delete().eq('schedule_id', scheduleId);
    await _supabase.client.from('schedules').delete().eq('id', scheduleId);
  }

  Future<void> toggleSchedule(String scheduleId, bool enabled) async {
    await _supabase.client
        .from('schedules')
        .update({'enabled': enabled, 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', scheduleId);
  }
}
