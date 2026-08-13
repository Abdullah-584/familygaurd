import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../domain/providers/app_management_provider.dart';
import '../widgets/app_list_tile.dart';

class InstalledAppsScreen extends ConsumerWidget {
  final String deviceId;

  const InstalledAppsScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(appsWithUsageProvider(deviceId));

    return Scaffold(
      appBar: AppBar(title: const Text('Installed Apps')),
      body: appsAsync.when(
        data: (apps) {
          if (apps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apps_outlined, size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: 16),
                  Text('No apps synced yet', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(appsWithUsageProvider(deviceId)),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: apps.length,
              separatorBuilder: (_, __) => const Divider(indent: 72, endIndent: 16),
              itemBuilder: (_, index) {
                final appWithUsage = apps[index];
                return AppListTile(
                  appWithUsage: appWithUsage,
                  onTap: () => context.push(
                    '${RouteNames.home}/devices/detail/$deviceId/apps/detail/${appWithUsage.app.packageName}',
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
