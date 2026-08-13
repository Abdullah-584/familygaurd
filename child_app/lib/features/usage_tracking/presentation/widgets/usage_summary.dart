import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class UsageSummary extends StatelessWidget {
  final int todayMinutes;
  final int mostUsedMinutes;
  final String mostUsedApp;

  const UsageSummary({
    super.key,
    this.todayMinutes = 0,
    this.mostUsedMinutes = 0,
    this.mostUsedApp = 'N/A',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today\'s Usage', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Row(
              children: [
                _statBox(context, 'Screen Time', '${todayMinutes}m', Icons.timer_outlined, AppColors.primary),
                const SizedBox(width: 12),
                _statBox(context, 'Top App', mostUsedApp.length > 8 ? '${mostUsedApp.substring(0, 8)}...' : mostUsedApp, Icons.star_outlined, AppColors.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ]),
          ],
        ),
      ),
    );
  }
}
