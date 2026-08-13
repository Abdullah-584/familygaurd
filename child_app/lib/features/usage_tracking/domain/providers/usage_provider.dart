import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/usage_repository.dart';

final usageProvider = Provider<UsageRepository>((ref) {
  return ref.read(usageRepositoryProvider);
});
