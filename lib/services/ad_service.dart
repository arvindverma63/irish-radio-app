import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/radio.dart';
import 'ad.dart';
import 'platform_name.dart';

/// Fetches the currently active ad and exposes analytics helpers
/// (port of useCurrentAd). Refreshes every 5 minutes.
class AdService extends ChangeNotifier {
  AdService({this.deviceId});

  String? deviceId;
  Ad? ad;
  int? _lastTrackedAdId;
  Timer? _timer;

  void start() {
    _fetchAd();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => _fetchAd());
  }

  Future<void> _fetchAd() async {
    try {
      final data = adsUrl.isNotEmpty ? await _fetchFromFeed() : await _fetchFromApi();
      if (data == null) {
        if (ad != null) {
          ad = null;
          notifyListeners();
        }
        _lastTrackedAdId = null;
        return;
      }
      ad = data;
      notifyListeners();

      // Only track impression when the ad actually changes.
      if (data.id != _lastTrackedAdId) {
        _lastTrackedAdId = data.id;
        trackImpression(data.id);
      }
    } catch (_) {
      // Silently fail — keep showing the current ad / placeholder.
    }
  }

  /// Reads the static ads.json (Vercel). Accepts a single ad object or a list;
  /// shows the first valid ad whose isActive isn't false.
  Future<Ad?> _fetchFromFeed() async {
    final uri = Uri.parse(adsUrl);
    final res = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode < 200 || res.statusCode >= 300) return null;
    final payload = jsonDecode(utf8.decode(res.bodyBytes));
    final candidates = payload is List ? payload : [payload];
    for (final c in candidates) {
      if (Ad.isValid(c) && (c as Map)['isActive'] != false) {
        return Ad.fromJson(Map<String, dynamic>.from(c), baseUrl: uri);
      }
    }
    return null;
  }

  /// Original behaviour: the api-server's /ads/current endpoint.
  Future<Ad?> _fetchFromApi() async {
    final res = await http
        .get(Uri.parse('$apiBase/ads/current'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode == 204 || res.statusCode < 200 || res.statusCode >= 300) {
      return null;
    }
    return Ad.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> _post(String path, Map<String, dynamic> body) async {
    if (!analyticsEnabled) return;
    try {
      await http
          .post(
            Uri.parse('$apiBase$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {/* silent */}
  }

  Future<void> trackImpression(int adId) => _post('/analytics/impression',
      {'adId': adId, 'platform': platformName, 'deviceId': deviceId});

  Future<void> trackClick(int adId) => _post('/analytics/click',
      {'adId': adId, 'platform': platformName, 'deviceId': deviceId});

  Future<void> trackListen() => _post('/analytics/listen',
      {'platform': platformName, 'deviceId': deviceId});

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
