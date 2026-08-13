import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors.dart';

class ChildSettingsScreen extends StatelessWidget {
  const ChildSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), automaticallyImplyLeading: false),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.textSecondary),
            title: const Text('Device Info'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
            onTap: () => context.go('/device-info'),
          ),
          const Divider(indent: 72),
          ListTile(
            leading: const Icon(Icons.sync, color: AppColors.textSecondary),
            title: const Text('Sync Status'),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ),
          const Divider(indent: 72),
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppColors.textSecondary),
            title: const Text('About FamilyGuard'),
          ),
          const Divider(indent: 72),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('FamilyGuard Child v1.0.0', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
          ),
        ],
      ),
    );
  }
}
