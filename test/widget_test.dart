import 'package:flutter_test/flutter_test.dart';
import 'package:irish_radio/services/ad.dart';
import 'package:irish_radio/services/radio_player.dart';

void main() {
  test('player starts stopped', () {
    expect(PlayerState.values.first, PlayerState.stopped);
  });

  test('ad validation requires id, title, imageUrl, linkUrl', () {
    expect(Ad.isValid({'id': 1, 'title': 't', 'imageUrl': 'i', 'linkUrl': 'l'}), isTrue);
    expect(Ad.isValid({'id': 1, 'title': 't', 'imageUrl': 'i'}), isFalse);
    expect(Ad.isValid([1]), isFalse);
  });

  test('relative imageUrl resolves against the feed URL', () {
    final base = Uri.parse('https://x.vercel.app/ads.json');
    final ad = Ad.fromJson(
      {'id': 1, 'title': 't', 'imageUrl': 'banners/a.png', 'linkUrl': 'l'},
      baseUrl: base,
    );
    expect(ad.imageUrl, 'https://x.vercel.app/banners/a.png');
    final abs = Ad.fromJson(
      {'id': 1, 'title': 't', 'imageUrl': 'https://cdn.com/b.png', 'linkUrl': 'l'},
      baseUrl: base,
    );
    expect(abs.imageUrl, 'https://cdn.com/b.png');
  });
}
