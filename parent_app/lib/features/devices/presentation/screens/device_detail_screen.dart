import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/date_utils.dart';
import '../../data/models/device_model.dart';
import '../../data/repositories/device_repository.dart';
import '../../domain/providers/device_provider.dart';
import '../widgets/device_status_badge.dart';
import '../widgets/pairing_code_dialog.dart';

class DeviceDetailScreen extends ConsumerWidget {
  final String deviceId;

  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceAsync = ref.watch(deviceProvider(deviceId));

    return deviceAsync.when(
      data: (device) => _DeviceDetailContent(device: device),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _DeviceDetailContent extends ConsumerStatefulWidget {
  final DeviceModel device;

  const _DeviceDetailContent({required this.device});

  @override
  ConsumerState<_DeviceDetailContent> createState() => _DeviceDetailContentState();
}

class _DeviceDetailContentState extends ConsumerState<_DeviceDetailContent> {
  StreamSubscription<DeviceModel>? _subscription;

  DeviceModel get device => widget.device;

  @override
  void initState() {
    super.initState();
    // Refresh the screen whenever the device row changes (e.g. heartbeat).
    _subscription = ref
        .read(deviceRepositoryProvider)
        .subscribeToDevice(device.id)
        .listen((_) => ref.invalidate(deviceProvider(device.id)));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(device.deviceName),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rename', child: Text('Rename')),
              const PopupMenuItem(value: 'pairing', child: Text('Pairing Code')),
              const PopupMenuItem(value: 'remove', child: Text('Remove Device')),
            ],
            onSelected: (value) async {
              switch (value) {
                case 'rename':
                  _renameDevice(context, ref);
                  break;
                case 'pairing':
                  _showPairingCode(context, ref);
                  break;
                case 'remove':
                  _removeDevice(context, ref);
                  break;
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatusSection(context),
          const SizedBox(height: 16),
          _buildInfoSection(context),
          const SizedBox(height: 16),
          _buildQuickActions(context),
        ],
      ),
    );
  }

  Widget _buildStatusSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: (device.isOnline ? AppColors.online : AppColors.offline).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.phone_android_rounded,
                size: 36,
                color: device.isOnline ? AppColors.online : AppColors.offline,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              device.deviceName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            DeviceStatusBadge(device: device),
            const SizedBox(height: 8),
            Text(
              device.lastSeenAt != null
                  ? 'Last seen ${AppDateUtils.timeAgo(device.lastSeenAt)}'
                  : 'Never connected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device Info', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const Divider(height: 24),
            _infoRow(context, 'Status', device.statusLabel),
            _infoRow(context, 'Enrollment', device.enrollmentStatus),
            _infoRow(context, 'Android', device.androidVersion ?? 'Unknown'),
            _infoRow(context, 'App Version', device.appVersion ?? 'Unknown'),
            _infoRow(context, 'Identifier', device.deviceIdentifier.isNotEmpty ? device.deviceIdentifier.substring(0, 8) : 'Not set'),
            _infoRow(context, 'Added', AppDateUtils.formatDate(device.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const Divider(height: 24),
            _actionButton(context, Icons.apps_rounded, 'Installed Apps', () => context.push('${RouteNames.home}/devices/detail/${device.id}/apps')),
            const Divider(height: 1),
            _actionButton(context, Icons.timer_outlined, 'Screen Time', () => context.push('${RouteNames.home}/screen-time')),
            const Divider(height: 1),
            _actionButton(context, Icons.schedule_outlined, 'Schedules', () => context.push('${RouteNames.home}/schedules')),
            const Divider(height: 1),
            _actionButton(context, Icons.center_focus_strong_outlined, 'Focus Mode', () => context.push('${RouteNames.home}/focus-mode')),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _renameDevice(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: device.deviceName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Device'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Device Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(deviceStateProvider.notifier).renameDevice(device.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPairingCode(BuildContext context, WidgetRef ref) async {
    final code = await ref.read(deviceStateProvider.notifier).generatePairingCode(device.id);
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => PairingCodeDialog(code: code),
      );
    }
  }

  void _removeDevice(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Device'),
        content: const Text('This will deactivate the device. The child app will stop synchronizing.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(deviceStateProvider.notifier).removeDevice(device.id);
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
