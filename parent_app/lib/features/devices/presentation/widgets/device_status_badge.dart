import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/device_model.dart';

class DeviceStatusBadge extends StatelessWidget {
  final DeviceModel device;

  const DeviceStatusBadge({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final isActive = device.enrollmentStatus == 'active';
    final statusColor = isActive
        ? (device.isOnline ? AppColors.online : AppColors.offline)
        : AppColors.attention;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            device.statusLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
