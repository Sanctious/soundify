@Tags(['live'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/dio_client.dart';
import 'package:soundify/core/storage/token_storage.dart';
import 'package:soundify/features/auth/data/auth_api.dart';
import 'package:soundify/features/auth/data/auth_repository.dart';
import 'package:soundify/features/catalog/data/tracks_api.dart';
import 'package:soundify/features/library/data/favorites_api.dart';
import 'package:soundify/features/library/data/playlists_api.dart';

import '../support/memory_secure_storage.dart';

/// End-to-end checks against the real server.
///
/// Runs only with `SOUNDIFY_LIVE=1`; account checks also need
/// `SOUNDIFY_EMAIL` and `SOUNDIFY_PASSWORD`. Every resource created is removed.
void main() {
  final env = Platform.environment;
  final live = env['SOUNDIFY_LIVE'] == '1';
  final email = env['SOUNDIFY_EMAIL'];
  final password = env['SOUNDIFY_PASSWORD'];
  final hasAccount = email != null && password != null;

  final storage = TokenStorage(MemorySecureStorage());
  final dio = DioClient.createAuthenticated(
    storage: storage,
    onSessionExpired: () {},
  );
  final tracks = TracksApi(dio);
  final favorites = FavoritesApi(dio);
  final playlists = PlaylistsApi(dio);
  final auth = AuthRepository(AuthApi(dio), storage);

  group('catalog', skip: !live, () {
    test('featured and paged tracks', () async {
      final featured = await tracks.featured();
      expect(featured.results, isNotEmpty);
      final first = await tracks.list(pageSize: 5);
      expect(first.results.length, 5);
      expect(first.hasMore, isTrue);
      final detail = await tracks.byId(first.results.first.id);
      expect(detail.streamUrl, contains('/stream'));
    });

    test('search finds tracks by artist name', () async {
      final result = await tracks.list(query: 'Coldplay', pageSize: 5);
      expect(result.results, isNotEmpty);
    });
  });

  group('account', skip: !(live && hasAccount), () {
    late String trackId;

    setUpAll(() async {
      await auth.login(email!, password!);
      trackId = (await tracks.featured(pageSize: 1)).results.first.id;
    });

    tearDownAll(() => auth.logout());

    test('profile', () async {
      final me = await auth.me();
      expect(me.email, email);
    });

    test('favorite round trip', () async {
      await favorites.add(trackId);
      await favorites.add(trackId);
      final liked = await favorites.list(pageSize: 50);
      expect(liked.results.map((t) => t.id), contains(trackId));
      final featured = await tracks.featured(pageSize: 50);
      expect(
        featured.results.firstWhere((t) => t.id == trackId).isFavorite,
        isTrue,
      );
      await favorites.remove(trackId);
      final after = await favorites.list(pageSize: 50);
      expect(after.results.map((t) => t.id), isNot(contains(trackId)));
    });

    test('playlist CRUD with tracks', () async {
      final created = await playlists.create(
        name: 'soundify-live-test',
        description: 'temporary',
      );
      try {
        final renamed = await playlists.update(created.id, name: 'renamed');
        expect(renamed.name, 'renamed');
        expect(renamed.description, 'temporary');

        await playlists.addTrack(created.id, trackId);
        var detail = await playlists.get(created.id);
        expect(detail.tracks.map((t) => t.id), [trackId]);

        await playlists.removeTrack(created.id, trackId);
        detail = await playlists.get(created.id);
        expect(detail.tracks, isEmpty);

        final mine = await playlists.list(pageSize: 50);
        expect(mine.results.map((p) => p.id), contains(created.id));
      } finally {
        await playlists.delete(created.id);
      }
      final mine = await playlists.list(pageSize: 50);
      expect(mine.results.map((p) => p.id), isNot(contains(created.id)));
    });
  });
}
