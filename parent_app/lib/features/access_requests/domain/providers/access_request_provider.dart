import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/access_request_repository.dart';
import '../../data/models/access_request_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';

final pendingRequestsProvider = FutureProvider<List<AccessRequest>>((ref) async {
  final parentId = ref.watch(authProvider).user?.id ?? '';
  return ref.read(accessRequestRepositoryProvider).getPendingRequests(parentId);
});
