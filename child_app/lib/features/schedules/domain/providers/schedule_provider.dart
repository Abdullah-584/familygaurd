import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../data/models/schedule_model.dart';

final childSchedulesProvider = FutureProvider<List<ChildScheduleModel>>((ref) async {
  return ref.read(childScheduleRepositoryProvider).getActiveSchedules();
});
