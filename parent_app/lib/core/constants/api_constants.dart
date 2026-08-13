class ApiConstants {
  ApiConstants._();

  // Supabase - use your own values
  static const String supabaseUrl = 'https://ixtfopyksvnypscqzmdm.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml4dGZvcHlrc3ZueXBzY3F6bWRtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4MDI5ODQsImV4cCI6MjEwMDM3ODk4NH0.aLVD3rh23G2BQckdCzEi54hTC-6xGF-aF-m_aVNk-m8';

  // Firebase
  static const String fcmServerKey = 'AIzaSyBr758HvVE3G9JZRDJy4WBLYZNlHYfwN18';

  // Endpoints
  static const String edgeFunctionsBase = '/functions/v1';
  static const String pairDevice = '$edgeFunctionsBase/pair-device';
  static const String syncUsage = '$edgeFunctionsBase/sync-usage';
  static const String syncApps = '$edgeFunctionsBase/sync-apps';
  static const String sendCommand = '$edgeFunctionsBase/send-command';
}
