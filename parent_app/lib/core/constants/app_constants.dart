class AppConstants {
  AppConstants._();

  static const String appName = 'FamilyGuard Parent';
  static const String appVersion = '1.0.0';
  static const String companyName = 'FamilyGuard';
  static const int pairingCodeLength = 8;
  static const int pairingCodeExpiryMinutes = 10;
  static const int syncIntervalMinutes = 5;
  static const int offlineThresholdMinutes = 30;
  static const int maxChildDevices = 10;
  static const int maxScheduleNameLength = 50;
  static const int maxAppLimitMinutes = 1440;

  static const List<int> focusModeDurations = [30, 60, 120];
  static const List<int> accessRequestDurations = [15, 30, 60];

  static const Duration realtimeTimeout = Duration(seconds: 30);
  static const Duration httpTimeout = Duration(seconds: 15);
}
