import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/errors/app_exception.dart';
import 'package:soundify/features/catalog/data/tracks_api.dart';
import 'package:soundify/features/library/data/favorites_api.dart';
import 'package:soundify/features/library/data/playlists_api.dart';

import '../support/recording_adapter.dart';

Map<String, dynamic> _error(String code) => {
  'error': {'code': code, 'message': code, 'details': <String, dynamic>{}},
};

void main() {
  group('TracksApi', () {
    test(
      'search sends trimmed query, ordering and clamped page size',
      () async {
        final adapter = RecordingAdapter(
          (_) => (status: 200, body: page([trackJson('x')], next: 'n')),
        );
        final result = await TracksApi(fakeDio(adapter)).list(
          query: '  coldplay ',
          ordering: TrackOrdering.titleAsc,
          page: 2,
          pageSize: 500,
        );
        expect(adapter.last.path, '/tracks');
        expect(adapter.last.queryParameters, {
          'q': 'coldplay',
          'ordering': 'title',
          'page': 2,
          'page_size': 50,
        });
        expect(result.hasMore, isTrue);
        expect(result.results.single.id, 'x');
      },
    );

    test('empty query is not sent', () async {
      final adapter = RecordingAdapter((_) => (status: 200, body: page([])));
      await TracksApi(fakeDio(adapter)).list(query: '   ');
      expect(adapter.last.queryParameters.containsKey('q'), isFalse);
    });

    test('missing track maps to notFound', () async {
      final adapter = RecordingAdapter(
        (_) => (status: 404, body: _error('track_not_found')),
      );
      await expectLater(
        TracksApi(fakeDio(adapter)).byId('nope'),
        throwsA(
          isA<AppException>().having(
            (e) => e.type,
            'type',
            AppExceptionType.notFound,
          ),
        ),
      );
    });
  });

  group('FavoritesApi', () {
    test('listed favorites are marked as liked', () async {
      final adapter = RecordingAdapter(
        (_) => (status: 200, body: page([trackJson('f')])),
      );
      final result = await FavoritesApi(fakeDio(adapter)).list();
      expect(result.results.single.isFavorite, isTrue);
    });

    test('add posts the track id and tolerates already_favorited', () async {
      final adapter = RecordingAdapter(
        (_) => (status: 409, body: _error('already_favorited')),
      );
      await FavoritesApi(fakeDio(adapter)).add('t1');
      expect(adapter.last.method, 'POST');
      expect(adapter.lastBody, {'track_id': 't1'});
    });

    test('remove sends DELETE to the track path', () async {
      final adapter = RecordingAdapter((_) => (status: 204, body: null));
      await FavoritesApi(fakeDio(adapter)).remove('t1');
      expect(adapter.last.method, 'DELETE');
      expect(adapter.last.path, '/favorites/t1');
    });
  });

  group('PlaylistsApi', () {
    final playlist = {'id': 7, 'name': 'Mix', 'track_count': 0};

    test('create omits blank description', () async {
      final adapter = RecordingAdapter((_) => (status: 201, body: playlist));
      final p = await PlaylistsApi(fakeDio(adapter))
          .create(name: ' Mix ', description: '  ');
      expect(adapter.lastBody, {'name': 'Mix', 'is_public': false});
      expect(p.id, 7);
    });

    test('update sends only the provided fields', () async {
      final adapter = RecordingAdapter((_) => (status: 200, body: playlist));
      await PlaylistsApi(fakeDio(adapter)).update(7, description: 'New');
      expect(adapter.last.method, 'PATCH');
      expect(adapter.last.path, '/playlists/7');
      expect(adapter.lastBody, {'description': 'New'});
    });

    test('addTrack returns the server position', () async {
      final adapter = RecordingAdapter(
        (_) => (
          status: 201,
          body: {'playlist_id': 7, 'track_id': 't', 'position': 3},
        ),
      );
      final pos = await PlaylistsApi(fakeDio(adapter)).addTrack(7, 't');
      expect(adapter.last.path, '/playlists/7/tracks');
      expect(adapter.lastBody, {'track_id': 't'});
      expect(pos, 3);
    });

    test('duplicate track surfaces already_in_playlist', () async {
      final adapter = RecordingAdapter(
        (_) => (status: 409, body: _error('already_in_playlist')),
      );
      await expectLater(
        PlaylistsApi(fakeDio(adapter)).addTrack(7, 't'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            'already_in_playlist',
          ),
        ),
      );
    });

    test('removeTrack and delete use DELETE paths', () async {
      final adapter = RecordingAdapter((_) => (status: 204, body: null));
      final api = PlaylistsApi(fakeDio(adapter));
      await api.removeTrack(7, 't');
      expect(adapter.last.path, '/playlists/7/tracks/t');
      await api.delete(7);
      expect(adapter.last.path, '/playlists/7');
      expect(adapter.last.method, 'DELETE');
    });
  });
}
