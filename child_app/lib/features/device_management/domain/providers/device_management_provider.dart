import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/device_management_repository.dart';

final deviceInfoProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  return ref.read(deviceManagementRepositoryProvider).getDeviceInfo();
});
