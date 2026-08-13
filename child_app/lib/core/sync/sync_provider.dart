import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_manager.dart';

/// Provides the singleton [SyncManager] to the widget tree.
final syncManagerProvider = Provider<SyncManager>((ref) {
  final manager = SyncManager.instance;
  ref.onDispose(manager.stop);
  return manager;
});
