import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_service.dart';
import '../models/device_model.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  return DeviceRepository();
});

class DeviceRepository {
  final SupabaseService _supabase = SupabaseService.instance;

  Future<List<DeviceModel>> getDevices(String parentId) async {
    final data = await _supabase.client
        .from('devices')
        .select()
        .eq('parent_id', parentId)
        .order('created_at', ascending: false);
    return (data as List).map((json) => DeviceModel.fromJson(json)).toList();
  }

  Future<DeviceModel> getDevice(String deviceId) async {
    final data = await _supabase.client
        .from('devices')
        .select()
        .eq('id', deviceId)
        .single();
    return DeviceModel.fromJson(data);
  }

  Future<DeviceModel> createDevice(String parentId, String deviceName) async {
    final code = _generatePairingCode();
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));
    final data = await _supabase.client
        .from('devices')
        .insert({
          'parent_id': parentId,
          'device_name': deviceName,
          'device_identifier': '',
          'enrollment_status': 'pending',
          'pairing_code': code,
          'pairing_code_expires_at': expiresAt.toIso8601String(),
        })
        .select()
        .single();
    return DeviceModel.fromJson(data);
  }

  Future<void> renameDevice(String deviceId, String newName) async {
    await _supabase.client
        .from('devices')
        .update({'device_name': newName})
        .eq('id', deviceId);
  }

  Future<void> removeDevice(String deviceId) async {
    await _supabase.client
        .from('devices')
        .update({'enrollment_status': 'deactivated'})
        .eq('id', deviceId);
  }

  Future<String> generatePairingCode(String deviceId) async {
    final code = _generatePairingCode();
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));
    await _supabase.client
        .from('devices')
        .update({
          'pairing_code': code,
          'pairing_code_expires_at': expiresAt.toIso8601String(),
        })
        .eq('id', deviceId);
    return code;
  }

  String _generatePairingCode() {
    final chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().microsecondsSinceEpoch;
    final buffer = StringBuffer();
    for (int i = 0; i < 8; i++) {
      buffer.write(chars[(random + i * 7) % chars.length]);
    }
    return buffer.toString();
  }

  /// Streams real-time `devices` row updates (online status, heartbeat, etc.)
  /// for [deviceId] via Supabase Realtime.
  Stream<DeviceModel> subscribeToDevice(String deviceId) {
    final controller = StreamController<DeviceModel>.broadcast();

    final channel = _supabase.client
        .channel('device-updates-$deviceId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'devices',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: deviceId,
          ),
          callback: (payload) {
            final record = payload.newRecord;
            if (record.isNotEmpty) {
              controller.add(DeviceModel.fromJson(record));
            }
          },
        )
        .subscribe();

    controller.onCancel = () {
      _supabase.client.removeChannel(channel);
    };

    return controller.stream;
  }
}
