class AppConstants {
  AppConstants._();

  static const String appName = 'FamilyGuard Child';
  static const String appVersion = '1.0.0';
  static const String supabaseUrl = 'https://ixtfopyksvnypscqzmdm.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml4dGZvcHlrc3ZueXBzY3F6bWRtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4MDI5ODQsImV4cCI6MjEwMDM3ODk4NH0.aLVD3rh23G2BQckdCzEi54hTC-6xGF-aF-m_aVNk-m8';
  static const int syncIntervalMinutes = 5;
  static const int usageUploadIntervalMinutes = 15;
  static const int maxOfflineDays = 7;
  static const String localDbName = 'familyguard_child.db';
  static const String prefKeyDeviceId = 'device_id';
  static const String prefKeyParentId = 'parent_id';
  static const String prefKeyPairingCode = 'pairing_code';
  static const String prefKeyEnrolled = 'is_enrolled';
  static const String prefKeyDeviceName = 'device_name';
}
