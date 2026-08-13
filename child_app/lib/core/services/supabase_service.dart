import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../storage/encrypted_preferences.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._();
  factory SupabaseService() => _instance;
  SupabaseService._();

  SupabaseClient? _client;

  SupabaseClient get client {
    if (_client == null) {
      throw StateError('Supabase not initialized. Call initialize() first.');
    }
    return _client!;
  }

  GoTrueClient get auth => client.auth;
  FunctionsClient get functions => client.functions;

  Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      publishableKey: AppConstants.supabaseAnonKey,
    );
    _client = Supabase.instance.client;

    // Re-attach the device identity header if this device is already paired,
    // so RLS grants the anonymous app access to its own data on restart.
    final deviceIdentifier = await EncryptedPreferences.instance.deviceIdentifier;
    if (deviceIdentifier != null && deviceIdentifier.isNotEmpty) {
      setDeviceHeaders(deviceIdentifier);
    }
  }

  /// Identifies this device to the backend via the `x-device-id` header.
  ///
  /// The header value must match the `device_identifier` stored on the
  /// device's row in the `devices` table. All RLS policies for the child app
  /// resolve the device through this header, so it must be set before any
  /// direct table access after pairing.
  void setDeviceHeaders(String deviceIdentifier) {
    _client?.headers = {'x-device-id': deviceIdentifier};
  }

  Future<void> signOut() async {
    await auth.signOut();
  }
}
