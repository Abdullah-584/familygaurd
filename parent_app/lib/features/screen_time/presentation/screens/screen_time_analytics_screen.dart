import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';


class ScreenTimeAnalyticsScreen extends ConsumerWidget {
  const ScreenTimeAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screen Time')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded, size: 64, color: AppColors.textTertiary),
            SizedBox(height: 16),
            Text('Screen time analytics', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
