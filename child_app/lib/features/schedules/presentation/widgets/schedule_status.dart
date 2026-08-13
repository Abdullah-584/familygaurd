import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../data/models/schedule_model.dart';

class ScheduleStatusWidget extends StatelessWidget {
  final ChildScheduleModel schedule;
  final bool isActive;

  const ScheduleStatusWidget({super.key, required this.schedule, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isActive ? AppColors.warning : AppColors.success).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isActive ? '${schedule.name} Active' : '${schedule.name} Inactive',
        style: TextStyle(fontSize: 11, color: isActive ? AppColors.warning : AppColors.success),
      ),
    );
  }
}
