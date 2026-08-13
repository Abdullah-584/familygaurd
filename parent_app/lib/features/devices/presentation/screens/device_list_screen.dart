import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../domain/providers/device_provider.dart';
import '../widgets/device_card.dart';

class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(deviceStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Devices'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Unique tag: this screen sits inside HomeScreen's IndexedStack alongside
        // other FABs, and duplicate default hero tags crash during transitions.
        heroTag: 'add-device-fab',
        onPressed: () => context.push('${RouteNames.home}/devices/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Device'),
      ),
      body: devicesAsync.when(
        data: (devices) {
          if (devices.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.devices_outlined, size: 72, color: AppColors.textTertiary),
                    const SizedBox(height: 16),
                    Text(
                      'No devices yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add your first child device to get started',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(deviceStateProvider.notifier).loadDevices(),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: devices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 0),
              itemBuilder: (_, index) {
                final device = devices[index];
                return DeviceCard(
                  device: device,
                  onTap: () => context.push(
                    '${RouteNames.home}/devices/detail/${device.id}',
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Failed to load devices', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.refresh(deviceStateProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
