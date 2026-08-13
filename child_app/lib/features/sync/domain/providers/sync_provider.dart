import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/sync_repository.dart';

final childSyncProvider = Provider<ChildSyncRepository>((ref) {
  return ref.read(childSyncRepositoryProvider);
});

final lastSyncProvider = FutureProvider<DateTime?>((ref) async {
  return ref.read(childSyncRepositoryProvider).getLastSyncTime();
});
