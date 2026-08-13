import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/models/schedule_model.dart';

class ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggle;

  const ScheduleCard({super.key, required this.schedule, this.onTap, this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: schedule.enabled ? AppColors.info.withValues(alpha: 0.1) : AppColors.textTertiary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.schedule_rounded, color: schedule.enabled ? AppColors.info : AppColors.textTertiary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(schedule.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          '${AppDateUtils.formatTime(AppDateUtils.parseTime(schedule.startTime))} - ${AppDateUtils.formatTime(AppDateUtils.parseTime(schedule.endTime))}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: schedule.enabled,
                    onChanged: onToggle,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                children: schedule.daysOfWeek.map((day) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      AppDateUtils.dayOfWeek(day),
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  );
                }).toList(),
              ),
              if (schedule.packageNames.length > 3) ...[
                const SizedBox(height: 8),
                Text('+${schedule.packageNames.length - 3} apps', style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
