import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/supabase_service.dart';
import '../models/command_model.dart';

final commandRepositoryProvider = Provider<CommandRepository>((ref) {
  return CommandRepository();
});

class CommandRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<void> sendCommand(String deviceId, String parentId, String type, Map<String, dynamic> payload) async {
    await _supabase.client.from('commands').insert({
      'device_id': deviceId,
      'parent_id': parentId,
      'command_type': type,
      'payload': payload,
      'status': 'PENDING',
    });
  }

  Future<List<CommandModel>> getDeviceCommands(String deviceId) async {
    final data = await _supabase.client
        .from('commands')
        .select()
        .eq('device_id', deviceId)
        .order('created_at', ascending: false)
        .limit(20);
    return (data as List).map((json) => CommandModel.fromJson(json)).toList();
  }
}
