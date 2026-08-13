import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/notification_model.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

class NotificationRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<AppNotification>> getNotifications(String parentId) async {
    final data = await _supabase.client
        .from('notifications')
        .select()
        .eq('parent_id', parentId)
        .order('created_at', ascending: false)
        .limit(50);
    return (data as List).map((json) => AppNotification.fromJson(json)).toList();
  }

  Future<int> getUnreadCount(String parentId) async {
    final data = await _supabase.client
        .from('notifications')
        .select('id')
        .eq('parent_id', parentId)
        .eq('is_read', false);
    return (data as List).length;
  }

  Future<void> markAsRead(String notificationId) async {
    await _supabase.client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  Future<void> markAllAsRead(String parentId) async {
    await _supabase.client
        .from('notifications')
        .update({'is_read': true})
        .eq('parent_id', parentId)
        .eq('is_read', false);
  }
}
