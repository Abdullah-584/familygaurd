import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/devices/domain/providers/device_provider.dart';
import '../../domain/providers/focus_mode_provider.dart';

class FocusModeScreen extends ConsumerWidget {
  const FocusModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusState = ref.watch(focusModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus Mode')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.center_focus_strong_rounded, size: 40, color: AppColors.warning),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      focusState.activeSession != null ? 'Focus Mode Active' : 'Focus Mode',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Restrict distractions and help your child focus',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (focusState.activeSession == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Duration', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      _durationButton(context, '30 minutes', 30, ref),
                      const SizedBox(height: 8),
                      _durationButton(context, '1 hour', 60, ref),
                      const SizedBox(height: 8),
                      _durationButton(context, '2 hours', 120, ref),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('What happens during Focus Mode?', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _benefitItem(Icons.block_outlined, 'Distracting apps are restricted'),
                      _benefitItem(Icons.check_circle_outlined, 'Educational apps remain available'),
                      _benefitItem(Icons.timer_outlined, 'Parent can end Focus Mode anytime'),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle, size: 48, color: AppColors.success),
                      const SizedBox(height: 16),
                      Text('Focus Mode is Active', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${focusState.activeSession!.durationMinutes} minutes', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.stop),
                          label: const Text('End Focus Mode'),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                          onPressed: () => ref.read(focusModeProvider.notifier).deactivateFocusMode(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _durationButton(BuildContext context, String label, int minutes, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          final devices = ref.read(deviceStateProvider).value ?? [];
          final manageable = devices
              .where((d) => d.enrollmentStatus == 'active' || d.enrollmentStatus == 'paired')
              .toList();
          if (manageable.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Add and pair a device before starting Focus Mode')),
            );
            return;
          }
          await ref
              .read(focusModeProvider.notifier)
              .activateFocusMode(manageable.first.id, minutes, []);
        },
        child: Text(label),
      ),
    );
  }

  Widget _benefitItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.success),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
