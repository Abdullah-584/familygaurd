import 'local_storage_service.dart';

class EncryptedPreferences {
  EncryptedPreferences._();
  static final EncryptedPreferences instance = EncryptedPreferences._();

  final LocalStorageService _storage = LocalStorageService();

  Future<String?> get deviceId => _storage.getString('device_id');
  Future<String?> get parentId => _storage.getString('parent_id');
  Future<String?> get deviceName => _storage.getString('device_name');
  Future<String?> get deviceIdentifier => _storage.getString('device_identifier');
  Future<bool?> get isEnrolled => _storage.getBool('is_enrolled');
  Future<String?> get pairingCode => _storage.getString('pairing_code');

  Future<void> setDeviceId(String id) => _storage.setString('device_id', id);
  Future<void> setParentId(String id) => _storage.setString('parent_id', id);
  Future<void> setEnrolled(bool enrolled) => _storage.setBool('is_enrolled', enrolled);
  Future<void> setPairingCode(String code) => _storage.setString('pairing_code', code);
  Future<void> setDeviceName(String name) => _storage.setString('device_name', name);
  Future<void> setDeviceIdentifier(String identifier) => _storage.setString('device_identifier', identifier);

  Future<void> clearAll() => _storage.clear();
}
