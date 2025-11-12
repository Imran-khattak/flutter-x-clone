import 'package:x_clone/data/services/storage_service.dart';

class BaseApi {
  // Set to true when testing on EMULATOR
  // Set to false when testing on REAL DEVICE
  static const bool USE_EMULATOR = false; // ⬅️ CHANGE THIS

  // ═══════════════════════════════════════════════════════════════

  // Your computer's local IP address (find using ipconfig/ifconfig)
  static const String REAL_DEVICE_IP = '192.168.0.104'; // ⬅️ UPDATE THIS
  static const String PORT = '5001';

  // Emulator special IP (don't change)
  static const String EMULATOR_IP = '10.0.2.2';

  // ═══════════════════════════════════════════════════════════════
  // AUTO-GENERATED URLS (Don't modify)
  // ═══════════════════════════════════════════════════════════════

  static String get _ip => USE_EMULATOR ? EMULATOR_IP : REAL_DEVICE_IP;

  // Socket.IO connects to root (without /api)
  static String get serverUrl => 'http://$_ip:$PORT';

  // REST API uses /api path
  static String get apiUrl => '$serverUrl/api';

  // For backwards compatibility
  static String get baseUrl => apiUrl;

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
  };

  static Future<Map<String, String>> get authHeaders async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
