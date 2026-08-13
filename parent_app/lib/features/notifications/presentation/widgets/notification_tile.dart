import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/notification_model.dart';

class NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback? onTap;

  const NotificationTile({super.key, required this.notification, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: _getIconColor().withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(_getIcon(), color: _getIconColor()),
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notification.message, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM d, h:mm a').format(notification.createdAt),
            style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
          ),
        ],
      ),
      trailing: notification.isRead
          ? null
          : Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
    );
  }

  IconData _getIcon() {
    switch (notification.type) {
      case 'device_online': return Icons.wifi;
      case 'device_offline': return Icons.wifi_off;
      case 'limit_reached': return Icons.timer_off;
      case 'access_request': return Icons.person_add;
      case 'tamper': return Icons.warning;
      default: return Icons.notifications;
    }
  }

  Color _getIconColor() {
    switch (notification.type) {
      case 'device_online': return AppColors.success;
      case 'device_offline': return AppColors.offline;
      case 'limit_reached': return AppColors.warning;
      case 'access_request': return AppColors.info;
      case 'tamper': return AppColors.error;
      default: return AppColors.primary;
    }
  }
}
