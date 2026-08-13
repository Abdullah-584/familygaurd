import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../../devices/presentation/screens/device_list_screen.dart';
import '../../../screen_time/presentation/screens/screen_time_analytics_screen.dart';
import '../../../schedules/presentation/screens/schedule_list_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../dashboard/domain/providers/dashboard_provider.dart';
import '../widgets/child_device_card.dart';
import '../widgets/quick_stats_card.dart';
import '../widgets/screen_time_chart.dart';
import '../widgets/most_used_apps.dart';
import '../widgets/quick_actions_row.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardProvider.notifier).loadDashboard();
    });
  }

  void _onNavChanged(int index) {
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 0:
        context.go(RouteNames.home);
        break;
      case 1:
        context.go('${RouteNames.home}/devices');
        break;
      case 2:
        context.go('${RouteNames.home}/screen-time');
        break;
      case 3:
        context.go('${RouteNames.home}/schedules');
        break;
      case 4:
        context.go('${RouteNames.home}/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final authState = ref.watch(authProvider);
    final devices = ref.watch(deviceListProvider);

    final screens = [
      _buildHome(context, dashboardState, authState, devices),
      const DeviceListScreen(),
      const ScreenTimeAnalyticsScreen(),
      const ScheduleListScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentNavIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        onDestinationSelected: _onNavChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.devices_outlined),
            selectedIcon: Icon(Icons.devices_rounded),
            label: 'Devices',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'Rules',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildHome(
    BuildContext context,
    DashboardState dashboardState,
    AuthState authState,
    AsyncValue<List<dynamic>> devices,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppDateUtils.greeting()}, ${authState.user?.displayName ?? 'Parent'}',
          style: const TextStyle(fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: (dashboardState.stats?.pendingRequestsCount ?? 0) > 0,
              label: Text('${dashboardState.stats?.pendingRequestsCount ?? 0}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push('${RouteNames.home}/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(dashboardProvider.notifier).loadDashboard(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          child: dashboardState.isLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(48),
                    child: CircularProgressIndicator(),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildActiveDeviceCard(devices),
                    const SizedBox(height: 8),
                    QuickStatsCard(stats: dashboardState.stats),
                    const SizedBox(height: 8),
                    QuickActionsRow(),
                    const SizedBox(height: 8),
                    if (dashboardState.weeklyUsage.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          'Screen Time',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      ScreenTimeChart(data: dashboardState.weeklyUsage),
                    ],
                    if (dashboardState.mostUsedApps.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          'Most Used Apps',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      MostUsedAppsList(apps: dashboardState.mostUsedApps),
                    ],
                    if (dashboardState.error != null)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppColors.warning),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Could not load some data. Pull to refresh.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildActiveDeviceCard(AsyncValue<List<dynamic>> devices) {
    return devices.when(
      data: (deviceList) {
        if (deviceList.isEmpty) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.devices_outlined, size: 48, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text('No devices added yet',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Add a device to start monitoring',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          )),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.push('${RouteNames.home}/devices/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Device'),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: deviceList.take(3).map((device) {
            return ChildDeviceCard(
              deviceName: device['device_name'] ?? 'Device',
              isOnline: device['is_online'] ?? false,
              lastSeen: device['last_seen_at'] != null
                  ? DateTime.parse(device['last_seen_at'] as String)
                  : null,
              screenTimeMinutes: 0,
              onTap: () => context.push(
                '${RouteNames.home}/devices/detail/${device['id']}',
              ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
    );
  }
}
