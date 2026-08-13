import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/supabase_service.dart';
import '../../../../core/storage/encrypted_preferences.dart';

final enrollmentRepositoryProvider = Provider<EnrollmentRepository>((ref) {
  return EnrollmentRepository();
});

class EnrollmentRepository {
  final SupabaseService _supabase = SupabaseService();
  final EncryptedPreferences _prefs = EncryptedPreferences.instance;
  final _uuid = const Uuid();

  /// Pairs this device with the parent account that owns the [pairingCode].
  ///
  /// Pairing goes through the `pair-device` edge function, which uses the
  /// service role key to look up the pending device row and activate it.
  /// A direct anonymous SELECT on `devices` is not possible under RLS.
  Future<bool> pairDevice(String pairingCode, String deviceName) async {
    try {
      final deviceIdentifier = _generateDeviceIdentifier();

      final androidVersion = await _getAndroidVersion();
      final appVersion = await _getAppVersion();

      final response = await _supabase.functions.invoke(
        'pair-device',
        body: {
          'pairing_code': pairingCode,
          'device_identifier': deviceIdentifier,
          'android_version': androidVersion,
          'app_version': appVersion,
          'device_name': deviceName,
        },
      );

      final data = response.data;
      if (data == null || data['success'] != true) return false;

      final device = data['device'] as Map<String, dynamic>;
      final deviceId = device['id'] as String?;
      if (deviceId == null) return false;

      await _prefs.setDeviceId(deviceId);
      await _prefs.setParentId(device['parent_id'] as String? ?? '');
      await _prefs.setDeviceName(deviceName);
      await _prefs.setDeviceIdentifier(deviceIdentifier);
      await _prefs.setEnrolled(true);

      // From now on every direct table access carries the device identity
      // that RLS uses to scope the anonymous app to its own data.
      _supabase.setDeviceHeaders(deviceIdentifier);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Kept for compatibility with the enrollment flow; the server-side pairing
  /// already activates the device, so this just confirms local state.
  Future<bool> completeEnrollment(String androidVersion, String appVersion) async {
    final deviceId = await _prefs.deviceId;
    if (deviceId == null) return false;
    await _prefs.setEnrolled(true);
    return true;
  }

  Future<bool> checkEnrollmentStatus() async {
    final enrolled = await _prefs.isEnrolled;
    return enrolled ?? false;
  }

  String _generateDeviceIdentifier() {
    return 'fg_${_uuid.v4()}';
  }

  Future<String?> _getAndroidVersion() async {
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.release;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _getAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return null;
    }
  }
}
