import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';

class ScheduleListScreen extends ConsumerWidget {
  const ScheduleListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedules')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule_outlined, size: 64, color: AppColors.textTertiary),
            SizedBox(height: 16),
            Text('Schedule management', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Unique tag: this screen sits inside HomeScreen's IndexedStack alongside
        // other FABs, and duplicate default hero tags crash during transitions.
        heroTag: 'new-schedule-fab',
        onPressed: () => context.push('${RouteNames.home}/schedules/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Schedule'),
      ),
    );
  }
}
