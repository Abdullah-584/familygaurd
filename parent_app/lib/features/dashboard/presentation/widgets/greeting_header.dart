import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class GreetingHeader extends StatelessWidget {
  final String name;
  final int deviceCount;
  final int pendingRequests;

  const GreetingHeader({
    super.key,
    required this.name,
    this.deviceCount = 0,
    this.pendingRequests = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $name',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  deviceCount > 0
                      ? '$deviceCount device${deviceCount > 1 ? 's' : ''} connected'
                      : 'No devices connected',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
          if (pendingRequests > 0)
          Badge(
            label: Text('$pendingRequests'),
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
