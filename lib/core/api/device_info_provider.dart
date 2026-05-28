/// Device Info Provider
/// 
/// Generates and persists a unique device ID for API authentication.
library;

import 'package:shared_preferences/shared_preferences.dart';

/// Provides device-specific information for API headers
class DeviceInfoProvider {
  static const String _deviceIdKey = 'jd_device_id';
  static String? _cachedDeviceId;

  /// Get or create a unique device ID
  /// The ID is persisted and reused across app sessions
  static Future<String> getDeviceId() async {
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    final prefs = await SharedPreferences.getInstance();
    String? deviceId = prefs.getString(_deviceIdKey);

    if (deviceId == null || deviceId.isEmpty) {
      // Generate a new UUID v4
      deviceId = _generateUUID();
      await prefs.setString(_deviceIdKey, deviceId);
    }

    _cachedDeviceId = deviceId;
    return deviceId;
  }

  /// Generate a UUID v4 string
  static String _generateUUID() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final random = now.toString().hashCode;
    
    // Simple UUID v4 generation
    final bytes = List<int>.generate(16, (i) {
      final r = (random + i * 13) % 256;
      return r;
    });

    // Set version (4) and variant (8, 9, a, or b)
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// Clear cached device ID (for testing)
  static void clearCache() {
    _cachedDeviceId = null;
  }
}

