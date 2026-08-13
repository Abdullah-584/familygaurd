import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/providers/app_management_provider.dart';

class AppDetailScreen extends ConsumerWidget {
  final String deviceId;
  final String packageName;

  const AppDetailScreen({super.key, required this.deviceId, required this.packageName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(appsWithUsageProvider(deviceId));

    return appsAsync.when(
      data: (apps) {
        final appWithUsage = apps.where((a) => a.app.packageName == packageName).firstOrNull;
        if (appWithUsage == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('App not found')));
        }

        final app = appWithUsage.app;
        final isRestricted = appWithUsage.restrictionType != null;
        final limitMinutes = appWithUsage.dailyLimitMinutes;

        return Scaffold(
          appBar: AppBar(title: Text(app.appName)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.apps_rounded, size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(app.appName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(app.packageName, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Usage', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const Divider(height: 24),
                      _usageRow(context, 'Today', AppDateUtils.formatDuration(appWithUsage.usageTodayMinutes)),
                      _usageRow(context, 'This Week', AppDateUtils.formatDuration(appWithUsage.usageWeekMinutes)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Restriction', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status', style: Theme.of(context).textTheme.bodyMedium),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: (isRestricted ? AppColors.error : AppColors.success).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isRestricted ? 'Restricted' : 'Allowed',
                              style: TextStyle(color: isRestricted ? AppColors.error : AppColors.success),
                            ),
                          ),
                        ],
                      ),
                      if (limitMinutes != null) ...[
                        const SizedBox(height: 8),
                        _usageRow(context, 'Daily Limit', AppDateUtils.formatDuration(limitMinutes)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: Icon(isRestricted ? Icons.lock_open_rounded : Icons.lock_outlined),
                label: Text(isRestricted ? 'Modify Restriction' : 'Set Restriction'),
                onPressed: () => context.push(
                  '${RouteNames.home}/devices/detail/$deviceId/apps/restrict/$packageName',
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(), body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _usageRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
