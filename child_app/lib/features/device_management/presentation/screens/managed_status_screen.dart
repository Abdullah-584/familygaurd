import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../domain/providers/device_management_provider.dart';
import '../widgets/status_card.dart';

class ManagedStatusScreen extends ConsumerWidget {
  const ManagedStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceInfoAsync = ref.watch(deviceInfoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Status'),
        automaticallyImplyLeading: false,
      ),
      body: deviceInfoAsync.when(
        data: (info) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StatusCard(
              icon: Icons.shield_rounded,
              title: 'Protected by FamilyGuard',
              subtitle: 'Your device is being managed to promote healthy digital habits',
              color: AppColors.success,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Device Info', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const Divider(height: 24),
                    _infoRow(context, 'Device Name', info?['device_name'] ?? 'Unknown'),
                    _infoRow(context, 'Status', (info?['is_online'] == true) ? 'Online' : 'Offline'),
                    _infoRow(context, 'Enrolled', info?['enrollment_status'] ?? 'Unknown'),
                    _infoRow(context, 'Android', info?['android_version'] ?? 'Unknown'),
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
                    Text('About FamilyGuard', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const Divider(height: 24),
                    Text(
                      'FamilyGuard helps parents manage screen time and set healthy digital boundaries. '
                      'This app does not collect personal messages, passwords, or private content.',
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
