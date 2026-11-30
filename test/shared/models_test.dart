import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/shared/models/paginated.dart';
import 'package:soundify/shared/models/track.dart';

void main() {
  final trackJson = <String, dynamic>{
    'id': 'ABC123',
    'title': 'Paradise',
    'artist': 'Coldplay',
    'album': 'Mylo Xyloto',
    'cover_url': 'https://example.com/c.jpg',
    'duration': 279,
    'stream_url': 'https://example.com/s/',
    'is_favorite': true,
  };

  test('Track parses server JSON', () {
    final t = Track.fromJson(trackJson);
    expect(t.id, 'ABC123');
    expect(t.duration, const Duration(seconds: 279));
    expect(t.isFavorite, isTrue);
    expect(t.toJson(), trackJson);
  });

  test('Track tolerates missing optional fields', () {
    final t = Track.fromJson({'id': 'X'});
    expect(t.title, '');
    expect(t.duration, Duration.zero);
    expect(t.isFavorite, isFalse);
  });

  test('Paginated parses page metadata and items', () {
    final page = Paginated.fromJson({
      'count': 588,
      'next': 'https://example.com/?page=2',
      'previous': null,
      'results': [trackJson],
    }, Track.fromJson);
    expect(page.count, 588);
    expect(page.hasMore, isTrue);
    expect(page.results.single.title, 'Paradise');
  });
}
