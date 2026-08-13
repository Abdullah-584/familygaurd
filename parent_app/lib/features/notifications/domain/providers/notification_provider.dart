import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/models/notification_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';

final notificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  final parentId = ref.watch(authProvider).user?.id ?? '';
  return ref.read(notificationRepositoryProvider).getNotifications(parentId);
});

final unreadCountProvider = FutureProvider<int>((ref) async {
  final parentId = ref.watch(authProvider).user?.id ?? '';
  return ref.read(notificationRepositoryProvider).getUnreadCount(parentId);
});
