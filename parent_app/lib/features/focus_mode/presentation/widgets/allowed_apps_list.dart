import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AllowedAppsList extends StatelessWidget {
  final List<String> allowedApps;

  const AllowedAppsList({super.key, required this.allowedApps});

  @override
  Widget build(BuildContext context) {
    if (allowedApps.isEmpty) {
      return const Text('No apps configured', style: TextStyle(color: AppColors.textSecondary));
    }
    return Column(
      children: allowedApps.map((app) => ListTile(
        leading: const Icon(Icons.check_circle, color: AppColors.success),
        title: Text(app),
        dense: true,
      )).toList(),
    );
  }
}
