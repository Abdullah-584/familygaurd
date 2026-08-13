import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _actionButton(
                    context,
                    icon: Icons.block_outlined,
                    label: 'Block App',
                    color: AppColors.error,
                    onTap: () => context.push('${RouteNames.home}/devices'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: _actionButton(
                    context,
                    icon: Icons.center_focus_strong_outlined,
                    label: 'Focus Mode',
                    color: AppColors.warning,
                    onTap: () => context.push('${RouteNames.home}/focus-mode'),
                  )),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _actionButton(
                    context,
                    icon: Icons.schedule_outlined,
                    label: 'Set Schedule',
                    color: AppColors.info,
                    onTap: () => context.push('${RouteNames.home}/schedules/create'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: _actionButton(
                    context,
                    icon: Icons.insights_outlined,
                    label: 'View Activity',
                    color: AppColors.success,
                    onTap: () => context.push('${RouteNames.home}/screen-time'),
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
