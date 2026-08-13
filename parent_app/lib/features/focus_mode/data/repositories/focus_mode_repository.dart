import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/focus_session_model.dart';

final focusModeRepositoryProvider = Provider<FocusModeRepository>((ref) {
  return FocusModeRepository();
});

class FocusModeRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<FocusSession> activateFocusMode(String deviceId, String parentId, int durationMinutes, List<String> allowedApps) async {
    final data = await _supabase.client
        .from('focus_sessions')
        .insert({
          'device_id': deviceId,
          'parent_id': parentId,
          'duration_minutes': durationMinutes,
          'started_at': DateTime.now().toIso8601String(),
          'is_active': true,
        })
        .select()
        .single();

    if (allowedApps.isNotEmpty) {
      await _supabase.client.from('focus_allowed_apps').insert(
        allowedApps.map((pkg) => {
          'session_id': data['id'],
          'package_name': pkg,
        }).toList(),
      );
    }

    return FocusSession.fromJson(data);
  }

  Future<void> deactivateFocusMode(String sessionId) async {
    await _supabase.client
        .from('focus_sessions')
        .update({'is_active': false, 'ended_at': DateTime.now().toIso8601String()})
        .eq('id', sessionId);
  }

  Future<FocusSession?> getActiveSession(String deviceId) async {
    final data = await _supabase.client
        .from('focus_sessions')
        .select('*, focus_allowed_apps(*)')
        .eq('device_id', deviceId)
        .eq('is_active', true)
        .maybeSingle();

    if (data == null) return null;
    final session = FocusSession.fromJson(data);
    final apps = (data['focus_allowed_apps'] as List?) ?? [];
    return FocusSession(
      id: session.id,
      deviceId: session.deviceId,
      parentId: session.parentId,
      durationMinutes: session.durationMinutes,
      startedAt: session.startedAt,
      isActive: session.isActive,
      allowedApps: apps.map((a) => a['package_name'] as String).toList(),
    );
  }
}
