import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';
import '../models/schedule_model.dart';

final childScheduleRepositoryProvider = Provider<ChildScheduleRepository>((ref) {
  return ChildScheduleRepository();
});

class ChildScheduleRepository {
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;

  Future<List<ChildScheduleModel>> getActiveSchedules() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return [];
    try {
      final data = await _supabase.client
          .from('schedules')
          .select('*, schedule_apps(*)')
          .eq('device_id', deviceId)
          .eq('enabled', true);

      return (data as List).map((json) {
        final schedule = ChildScheduleModel.fromJson(json);
        final apps = (json['schedule_apps'] as List?) ?? [];
        return ChildScheduleModel(
          id: schedule.id,
          name: schedule.name,
          startTime: schedule.startTime,
          endTime: schedule.endTime,
          daysOfWeek: schedule.daysOfWeek,
          restrictionAction: schedule.restrictionAction,
          enabled: schedule.enabled,
          packageNames: apps.map((a) => a['package_name'] as String).toList(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  bool isScheduleActive(ChildScheduleModel schedule) {
    final now = DateTime.now();
    if (!schedule.daysOfWeek.contains(now.weekday)) return false;

    final startParts = schedule.startTime.split(':');
    final endParts = schedule.endTime.split(':');
    final startMinutes = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
    final currentMinutes = now.hour * 60 + now.minute;

    if (startMinutes <= endMinutes) {
      return currentMinutes >= startMinutes && currentMinutes < endMinutes;
    } else {
      return currentMinutes >= startMinutes || currentMinutes < endMinutes;
    }
  }
}
