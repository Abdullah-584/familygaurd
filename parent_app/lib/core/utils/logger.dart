import 'dart:developer' as dev;

class Logger {
  Logger._();

  static const String _tag = 'FamilyGuard';

  static void info(String message) {
    dev.log('[INFO] [$message]', name: _tag);
  }

  static void warning(String message) {
    dev.log('[WARNING] $message', name: _tag);
  }

  static void error(String message, [Object? error, StackTrace? stack]) {
    dev.log('[ERROR] $message', name: _tag, error: error, stackTrace: stack);
  }

  static void debug(String message) {
    dev.log('[DEBUG] $message', name: _tag);
  }
}