import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/access_request_model.dart';

final accessRequestRepositoryProvider = Provider<AccessRequestRepository>((ref) {
  return AccessRequestRepository();
});

class AccessRequestRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<AccessRequest>> getPendingRequests(String parentId) async {
    final devices = await _supabase.client
        .from('devices')
        .select('id')
        .eq('parent_id', parentId);
    final deviceIds = devices.map((d) => d['id'] as String).toList();
    if (deviceIds.isEmpty) return [];

    final data = await _supabase.client
        .from('access_requests')
        .select()
        .inFilter('device_id', deviceIds)
        .eq('status', 'pending')
        .order('requested_at', ascending: false);
    return (data as List).map((json) => AccessRequest.fromJson(json)).toList();
  }

  Future<void> approveRequest(String requestId, int minutes) async {
    await _supabase.client
        .from('access_requests')
        .update({
          'status': 'approved',
          'approved_minutes': minutes,
          'resolved_at': DateTime.now().toIso8601String(),
        })
        .eq('id', requestId);
  }

  Future<void> denyRequest(String requestId) async {
    await _supabase.client
        .from('access_requests')
        .update({
          'status': 'denied',
          'resolved_at': DateTime.now().toIso8601String(),
        })
        .eq('id', requestId);
  }
}
