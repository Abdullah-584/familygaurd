import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/device_repository.dart';
import '../../data/models/device_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';

final deviceListProvider = FutureProvider<List<dynamic>>((ref) async {
  final parentId = ref.watch(authProvider).user?.id ?? '';
  if (parentId.isEmpty) return [];
  final supabase = ref.read(deviceRepositoryProvider);
  final data = await supabase.getDevices(parentId);
  return data.map((d) => {
    'id': d.id,
    'device_name': d.deviceName,
    'device_identifier': d.deviceIdentifier,
    'is_online': d.isOnline,
    'last_seen_at': d.lastSeenAt?.toIso8601String(),
    'enrollment_status': d.enrollmentStatus,
  }).toList();
});

final deviceProvider = FutureProvider.family<DeviceModel, String>((ref, deviceId) async {
  final repo = ref.read(deviceRepositoryProvider);
  return repo.getDevice(deviceId);
});

class DeviceNotifier extends Notifier<AsyncValue<List<DeviceModel>>> {
  @override
  AsyncValue<List<DeviceModel>> build() {
    // Load asynchronously: writing to `state` synchronously during build()
    // throws in Riverpod 3.
    Future.microtask(loadDevices);
    return const AsyncValue.loading();
  }

  Future<void> loadDevices() async {
    state = const AsyncValue.loading();
    try {
      final devices = await ref.read(deviceRepositoryProvider).getDevices(ref.read(authProvider).user?.id ?? '');
      state = AsyncValue.data(devices);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<DeviceModel> addDevice(String deviceName) async {
    final device = await ref.read(deviceRepositoryProvider).createDevice(ref.read(authProvider).user?.id ?? '', deviceName);
    await loadDevices();
    return device;
  }

  Future<void> renameDevice(String deviceId, String newName) async {
    await ref.read(deviceRepositoryProvider).renameDevice(deviceId, newName);
    await loadDevices();
  }

  Future<void> removeDevice(String deviceId) async {
    await ref.read(deviceRepositoryProvider).removeDevice(deviceId);
    await loadDevices();
  }

  Future<String> generatePairingCode(String deviceId) async {
    return ref.read(deviceRepositoryProvider).generatePairingCode(deviceId);
  }
}

final deviceStateProvider = NotifierProvider<DeviceNotifier, AsyncValue<List<DeviceModel>>>(DeviceNotifier.new);
