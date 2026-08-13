import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class SyncStatusBadge extends StatelessWidget {
  final bool isOnline;
  final DateTime? lastSync;

  const SyncStatusBadge({super.key, required this.isOnline, this.lastSync});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isOnline ? AppColors.online : AppColors.offline).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isOnline ? 'Connected' : 'Offline',
        style: TextStyle(fontSize: 11, color: isOnline ? AppColors.online : AppColors.offline),
      ),
    );
  }
}
