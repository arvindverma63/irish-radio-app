class Ad {
  final int id;
  final String title;
  final String imageUrl;
  final String linkUrl;
  final bool isActive;
  final int impressions;
  final int clicks;
  final String createdAt;

  const Ad({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.linkUrl,
    required this.isActive,
    required this.impressions,
    required this.clicks,
    required this.createdAt,
  });

  /// True when [j] has the required fields (same check the API server used).
  static bool isValid(Object? j) =>
      j is Map &&
      j['id'] is num &&
      j['title'] is String &&
      j['imageUrl'] is String &&
      j['linkUrl'] is String;

  /// [baseUrl] resolves a relative imageUrl (e.g. "banners/x.png") against the
  /// feed's own URL, so ads.json can reference images next to it.
  factory Ad.fromJson(Map<String, dynamic> j, {Uri? baseUrl}) => Ad(
        id: (j['id'] as num).toInt(),
        title: (j['title'] ?? '') as String,
        imageUrl: _resolve((j['imageUrl'] ?? '') as String, baseUrl),
        linkUrl: (j['linkUrl'] ?? '') as String,
        isActive: (j['isActive'] ?? true) as bool,
        impressions: ((j['impressions'] ?? 0) as num).toInt(),
        clicks: ((j['clicks'] ?? 0) as num).toInt(),
        createdAt: (j['createdAt'] ?? '') as String,
      );

  static String _resolve(String url, Uri? base) {
    if (url.isEmpty || base == null) return url;
    try {
      return base.resolve(url).toString();
    } catch (_) {
      return url;
    }
  }
}
