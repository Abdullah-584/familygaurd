import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/app_management_repository.dart';
import '../../data/models/installed_app_model.dart';
import '../../data/models/app_restriction_model.dart';

final appsWithUsageProvider = FutureProvider.family<List<AppWithUsage>, String>((ref, deviceId) async {
  return ref.read(appManagementRepositoryProvider).getAppsWithUsage(deviceId);
});

final appRestrictionProvider = FutureProvider.family<AppRestriction?, ({String deviceId, String packageName})>((ref, params) async {
  return ref.read(appManagementRepositoryProvider).getAppRestriction(params.deviceId, params.packageName);
});

final appManagementProvider = Provider<AppManagementRepository>((ref) {
  return ref.read(appManagementRepositoryProvider);
});
