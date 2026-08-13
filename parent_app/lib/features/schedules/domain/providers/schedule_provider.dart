import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../data/models/schedule_model.dart';

final scheduleListProvider = FutureProvider.family<List<ScheduleModel>, String>((ref, deviceId) async {
  return ref.read(scheduleRepositoryProvider).getSchedules(deviceId);
});

final scheduleProvider = Provider<ScheduleRepository>((ref) {
  return ref.read(scheduleRepositoryProvider);
});
