import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/permission_card.dart';

class PermissionSetupScreen extends ConsumerWidget {
  const PermissionSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Grant Permissions',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'FamilyGuard needs these permissions to help manage screen time and enforce healthy boundaries.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 24),
          PermissionCard(
            icon: Icons.visibility_outlined,
            title: 'Usage Access',
            description: 'See which apps are used and for how long. No personal content is collected.',
            isGranted: false,
          ),
          const SizedBox(height: 8),
          PermissionCard(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Device Management',
            description: 'Enforce app restrictions and schedules set by your parent.',
            isGranted: false,
          ),
          const SizedBox(height: 8),
          PermissionCard(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            description: 'Receive important alerts about restrictions and changes.',
            isGranted: false,
          ),
          const SizedBox(height: 8),
          PermissionCard(
            icon: Icons.battery_charging_full_outlined,
            title: 'Battery Optimization',
            description: 'Allow FamilyGuard to run in the background for continuous protection.',
            isGranted: false,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => context.go('/success'),
              child: const Text('Grant Permissions'),
            ),
          ),
        ],
      ),
    );
  }
}
