import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/settings_repository.dart';

final settingsProvider = Provider<SettingsRepository>((ref) {
  return ref.read(settingsRepositoryProvider);
});
