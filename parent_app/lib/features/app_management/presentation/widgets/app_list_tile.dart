import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/models/installed_app_model.dart';

class AppListTile extends StatelessWidget {
  final AppWithUsage appWithUsage;
  final VoidCallback? onTap;

  const AppListTile({super.key, required this.appWithUsage, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRestricted = appWithUsage.restrictionType != null;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.apps_rounded, size: 22, color: AppColors.primary),
      ),
      title: Text(
        appWithUsage.app.appName,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        appWithUsage.app.packageName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isRestricted)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Blocked', style: TextStyle(fontSize: 10, color: AppColors.error)),
            ),
          if (appWithUsage.usageTodayMinutes > 0)
            Text(
              AppDateUtils.formatDuration(appWithUsage.usageTodayMinutes),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}
