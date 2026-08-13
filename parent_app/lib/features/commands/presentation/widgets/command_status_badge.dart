import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class CommandStatusBadge extends StatelessWidget {
  final String status;
  const CommandStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'EXECUTED':
        color = AppColors.success;
        break;
      case 'FAILED':
        color = AppColors.error;
        break;
      case 'RECEIVED':
        color = AppColors.info;
        break;
      default:
        color = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(status, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
    );
  }
}
