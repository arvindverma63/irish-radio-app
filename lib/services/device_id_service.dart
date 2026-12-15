import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/radio.dart';
import 'platform_name.dart';

/// Stable device id that persists across app opens (port of useDeviceId).
/// On first launch the device is registered as a new install; on later opens
/// the backend increments the session count.
class DeviceIdService {
  static const _key = '@irish_radio/device_id';

  String? deviceId;
  bool isNewInstall = false;

  static String _generate() {
    final r = Random();
    final rand = List.generate(9, (_) => r.nextInt(36).toRadixString(36)).join();
    return DateTime.now().millisecondsSinceEpoch.toRadixString(36) + rand;
  }

  Future<String?> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var id = prefs.getString(_key);
      if (id == null) {
        id = _generate();
        await prefs.setString(_key, id);
      }
      deviceId = id;

      // Register with backend — non-critical, never blocks the UI.
      _register(id);
    } catch (_) {/* ignore */}
    return deviceId;
  }

  Future<void> _register(String id) async {
    if (!analyticsEnabled) return;
    try {
      final res = await http
          .post(
            Uri.parse('$apiBase/analytics/install'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'deviceId': id, 'platform': platformName}),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(res.body);
        isNewInstall = data is Map && data['isNewInstall'] == true;
      }
    } catch (_) {/* silent */}
  }
}
