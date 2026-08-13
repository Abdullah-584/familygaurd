class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.isEmpty) return 'Name is required';
    if (value.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? deviceName(String? value) {
    if (value == null || value.isEmpty) return 'Device name is required';
    if (value.length < 2) return 'Name must be at least 2 characters';
    if (value.length > 50) return 'Name must be less than 50 characters';
    return null;
  }

  static String? pairingCode(String? value) {
    if (value == null || value.isEmpty) return 'Pairing code is required';
    if (value.length != 8) return 'Code must be 8 characters';
    return null;
  }

  static String? scheduleName(String? value) {
    if (value == null || value.isEmpty) return 'Schedule name is required';
    if (value.length > 50) return 'Name must be less than 50 characters';
    return null;
  }

  static String? durationMinutes(String? value) {
    if (value == null || value.isEmpty) return 'Duration is required';
    final minutes = int.tryParse(value);
    if (minutes == null || minutes <= 0) return 'Enter a valid number';
    if (minutes > 1440) return 'Cannot exceed 24 hours';
    return null;
  }
}