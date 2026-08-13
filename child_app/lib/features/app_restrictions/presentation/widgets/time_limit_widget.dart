import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class TimeLimitWidget extends StatelessWidget {
  final int usedMinutes;
  final int limitMinutes;
  final String label;

  const TimeLimitWidget({
    super.key,
    required this.usedMinutes,
    required this.limitMinutes,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (usedMinutes / limitMinutes).clamp(0.0, 1.0);
    final remaining = limitMinutes - usedMinutes;
    final isNearLimit = remaining <= 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13)),
            Text(
              '${usedMinutes}m / ${limitMinutes}m',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isNearLimit ? AppColors.error : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: AppColors.textTertiary.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation(
              isNearLimit ? AppColors.error : AppColors.primary,
            ),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
