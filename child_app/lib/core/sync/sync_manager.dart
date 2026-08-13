import 'dart:async';

import '../services/platform_channel_service.dart';
import '../services/supabase_service.dart';
import '../storage/encrypted_preferences.dart';
import '../../features/app_restrictions/data/repositories/restriction_repository.dart';
import '../../features/schedules/data/repositories/schedule_repository.dart';
import '../../features/sync/data/repositories/sync_repository.dart';
import '../../features/usage_tracking/data/models/usage_model.dart';
import '../../features/usage_tracking/data/repositories/usage_repository.dart';

/// Drives the child app's background behaviour:
///
/// 1. Heartbeat – marks the device online in Supabase.
/// 2. Enforcement – applies `app_restrictions` and active `schedules` by
///    blocking/unblocking apps through the native platform channel.
/// 3. Commands – polls pending remote commands via the `process-commands`
///    edge function and executes them.
/// 4. Usage – collects today's usage stats and uploads them.
///
/// The loop runs on a periodic timer while the app is open; the native
/// WorkManager keeps the device marked online after reboot.
class SyncManager {
  SyncManager._();
  static final SyncManager instance = SyncManager._();

  final PlatformChannelService _platform = PlatformChannelService();
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;
  final RestrictionRepository _restrictions = RestrictionRepository();
  final ChildScheduleRepository _schedules = ChildScheduleRepository();
  final UsageRepository _usage = UsageRepository();
  final ChildSyncRepository _sync = ChildSyncRepository();

  static const Duration syncInterval = Duration(minutes: 5);

  Timer? _timer;
  bool _syncing = false;
  DateTime? _lastSync;
  final Set<String> _appliedBlocks = <String>{};

  DateTime? get lastSync => _lastSync;
  bool get isSyncing => _syncing;

  /// Starts the periodic sync loop and runs one sync immediately.
  void start() {
    _timer ??= Timer.periodic(syncInterval, (_) => syncNow());
    syncNow();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Runs one full sync cycle. Safe to call concurrently; overlapping runs
  /// are skipped.
  Future<void> syncNow() async {
    if (_syncing) return;
    _syncing = true;
    try {
      await _sync.syncNow();
      await _applyRestrictions();
      await _processCommands();
      await _uploadUsage();
      _lastSync = DateTime.now();
    } catch (_) {
      // Individual steps swallow their own errors so a single failure never
      // kills the loop.
    } finally {
      _syncing = false;
    }
  }

  Future<void> _applyRestrictions() async {
    final restrictions = await _restrictions.getRestrictions();
    final schedules = await _schedules.getActiveSchedules();

    final blocked = <String>{};

    for (final restriction in restrictions) {
      if (restriction.enabled && restriction.restrictionType == 'block') {
        blocked.add(restriction.packageName);
      }
    }

    for (final schedule in schedules) {
      if (!_schedules.isScheduleActive(schedule)) continue;
      if (schedule.restrictionAction == 'block') {
        blocked.addAll(schedule.packageNames);
      } else if (schedule.restrictionAction == 'allow_only') {
        // Allow-list mode: everything except the allowed apps is blocked.
        final allowed = schedule.packageNames.toSet();
        final installed = await _platform.getInstalledApps() ?? const [];
        for (final app in installed) {
          final packageName = app['package_name'] as String?;
          if (packageName == null) continue;
          if (allowed.contains(packageName)) continue;
          if (_isSystemCritical(packageName)) continue;
          blocked.add(packageName);
        }
      }
    }

    // Unblock apps that are no longer restricted, then block new ones.
    for (final packageName in _appliedBlocks.difference(blocked)) {
      await _platform.unblockApp(packageName);
      _appliedBlocks.remove(packageName);
    }
    for (final packageName in blocked.difference(_appliedBlocks)) {
      final ok = await _platform.blockApp(packageName);
      if (ok) _appliedBlocks.add(packageName);
    }
  }

  Future<void> _processCommands() async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return;

    final response = await _supabase.functions.invoke(
      'process-commands',
      body: {'device_id': deviceId},
    );
    final data = response.data;
    if (data == null || data['success'] != true) return;

    final commands = (data['commands'] as List?) ?? const [];
    for (final command in commands) {
      final id = command['id'];
      if (id == null) continue;
      final type = command['command_type'] as String? ?? '';
      final payload = (command['payload'] as Map?) ?? const {};

      bool executed;
      switch (type) {
        case 'BLOCK_APP':
          executed = await _platform.blockApp(payload['package_name'] as String? ?? '');
          break;
        case 'UNBLOCK_APP':
          executed = await _platform.unblockApp(payload['package_name'] as String? ?? '');
          break;
        case 'LOCK_DEVICE':
          await _platform.lockDevice();
          executed = true;
          break;
        case 'SYNC_CONFIG':
        case 'UPDATE_APP_LIMIT':
        case 'UPDATE_SCHEDULE':
        case 'ALLOW_TEMPORARY_ACCESS':
        case 'ACTIVATE_FOCUS_MODE':
        case 'DEACTIVATE_FOCUS_MODE':
          // These are reflected through restriction/schedule sync; nothing
          // extra to execute locally.
          executed = true;
          break;
        default:
          executed = false;
      }

      await _supabase.client
          .from('commands')
          .update({
            'status': executed ? 'EXECUTED' : 'FAILED',
            'executed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    }
  }

  Future<void> _uploadUsage() async {
    final usage = await _platform.getTodayUsage();
    if (usage == null) return;

    final apps = (usage['apps'] as List?) ?? const [];
    for (final app in apps) {
      final packageName = app['package_name'] as String?;
      if (packageName == null) continue;
      await _usage.cacheUsage(
        UsageModel(
          packageName: packageName,
          durationMinutes: (app['duration_minutes'] as int?) ?? 0,
        ),
      );
    }
    await _usage.uploadCachedUsage();
  }

  /// Packages that must never be blocked because the device becomes unusable.
  bool _isSystemCritical(String packageName) {
    const critical = <String>{
      'com.familyguard.child_app',
      'com.android.settings',
      'com.android.systemui',
      'com.android.permissioncontroller',
      'com.android.packageinstaller',
      'com.android.providers.settings',
      // Common launchers
      'com.android.launcher',
      'com.android.launcher3',
      'com.google.android.apps.nexuslauncher',
      'com.miui.home',
      'com.sec.android.app.launcher',
      'com.oppo.launcher',
      'com.vivo.launcher',
    };
    return critical.contains(packageName);
  }
}
