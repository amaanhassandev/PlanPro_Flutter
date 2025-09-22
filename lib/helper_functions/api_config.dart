import 'package:get_storage/get_storage.dart';

/// Central base URL manager (persisted so changing once reflects everywhere).
class ApiConfig {
  static final GetStorage _box = GetStorage();
  static const _kBase = 'api::base_url';

  /// Default local dev URL (Android emulator vs desktop)
  static String _defaultBase() {
    //final host = GetPlatform.isAndroid ? '10.193.252.130' : '10.193.252.130';
    //return 'http://$host:8000/api/v1';
    return 'https://appbackend.deveonic.tech/api/v1';
  }

  /// Current base URL (persisted)
  static String get baseUrl => _box.read(_kBase) ?? _defaultBase();

  /// Update base URL globally (e.g., 'https://api.myapp.com/v1')
  static set baseUrl(String url) => _box.write(_kBase, url);
}
