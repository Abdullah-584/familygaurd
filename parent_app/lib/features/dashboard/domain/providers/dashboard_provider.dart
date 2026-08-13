import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../data/models/dashboard_stats_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';

class DashboardState {
  final DashboardStats? stats;
  final List<DailyUsage> weeklyUsage;
  final List<AppUsageSummary> mostUsedApps;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.stats,
    this.weeklyUsage = const [],
    this.mostUsedApps = const [],
    this.isLoading = false,
    this.error,
  });

  DashboardState copyWith({
    DashboardStats? stats,
    List<DailyUsage>? weeklyUsage,
    List<AppUsageSummary>? mostUsedApps,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      stats: stats ?? this.stats,
      weeklyUsage: weeklyUsage ?? this.weeklyUsage,
      mostUsedApps: mostUsedApps ?? this.mostUsedApps,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class DashboardNotifier extends Notifier<DashboardState> {
  @override
  DashboardState build() {
    // Load asynchronously: writing to `state` synchronously during build()
    // throws in Riverpod 3.
    Future.microtask(loadDashboard);
    return DashboardState();
  }

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        ref.read(dashboardRepositoryProvider).getDashboardStats(ref.read(authProvider).user?.id ?? ''),
        ref.read(dashboardRepositoryProvider).getWeeklyUsage(ref.read(authProvider).user?.id ?? ''),
        ref.read(dashboardRepositoryProvider).getMostUsedApps(ref.read(authProvider).user?.id ?? ''),
      ]);
      state = DashboardState(
        stats: results[0] as DashboardStats,
        weeklyUsage: results[1] as List<DailyUsage>,
        mostUsedApps: results[2] as List<AppUsageSummary>,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final dashboardProvider = NotifierProvider<DashboardNotifier, DashboardState>(DashboardNotifier.new);
