import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/models/dashboard_stats_model.dart';

class QuickStatsCard extends StatelessWidget {
  final DashboardStats? stats;

  const QuickStatsCard({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats == null) return const SizedBox();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Overview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStat(context, 'Screen Time', AppDateUtils.formatDuration(stats!.totalScreenTimeMinutes), Icons.timer_outlined, AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _buildStat(context, 'Top App', stats!.mostUsedApp.length > 8 ? '${stats!.mostUsedApp.substring(0, 8)}...' : stats!.mostUsedApp, Icons.star_outlined, AppColors.warning)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStat(context, 'Restricted', '${stats!.restrictedAppsCount}', Icons.block_outlined, AppColors.error)),
                const SizedBox(width: 12),
                Expanded(child: _buildStat(context, 'Schedules', '${stats!.activeSchedulesCount}', Icons.schedule_outlined, AppColors.info)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
