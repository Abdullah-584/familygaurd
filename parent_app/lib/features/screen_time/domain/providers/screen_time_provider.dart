import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/screen_time_repository.dart';

final screenTimeRepository = Provider<ScreenTimeRepository>((ref) {
  return ref.read(screenTimeRepositoryProvider);
});
