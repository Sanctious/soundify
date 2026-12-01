import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/errors/app_exception.dart';
import 'package:soundify/features/auth/presentation/session_controller.dart';
import 'package:soundify/features/library/data/favorites_api.dart';
import 'package:soundify/features/library/data/library_providers.dart';
import 'package:soundify/features/library/data/playlists_api.dart';
import 'package:soundify/features/library/presentation/library_providers.dart';
import 'package:soundify/shared/models/paginated.dart';
import 'package:soundify/shared/models/playlist.dart';
import 'package:soundify/shared/models/track.dart';
import 'package:soundify/shared/models/user.dart';

Track _track(String id) => Track(
  id: id,
  title: id,
  artist: '',
  album: '',
  coverUrl: '',
  duration: Duration.zero,
  streamUrl: '',
);

/// Session stand-in that is always signed in.
class SignedInSession extends SessionController {
  @override
  SessionState build() => const SessionState(
    SessionStatus.authenticated,
    user: User(id: 1, username: 'u', email: 'u@x.io'),
  );
}

/// Favorites endpoints backed by an in-memory list, optionally failing writes.
class FakeFavoritesApi extends FavoritesApi {
  FakeFavoritesApi(this.liked) : super(Dio());

  final List<Track> liked;
  bool failWrites = false;

  @override
  Future<Paginated<Track>> list({int page = 1, int pageSize = 20}) async =>
      Paginated(count: liked.length, results: List.of(liked));

  @override
  Future<void> add(String trackId) async {
    if (failWrites) {
      throw const AppException(type: AppExceptionType.network, message: 'x');
    }
    liked.insert(0, _track(trackId));
  }

  @override
  Future<void> remove(String trackId) async {
    if (failWrites) {
      throw const AppException(type: AppExceptionType.network, message: 'x');
    }
    liked.removeWhere((t) => t.id == trackId);
  }
}

/// Playlist endpoints backed by in-memory playlists.
class FakePlaylistsApi extends PlaylistsApi {
  FakePlaylistsApi() : super(Dio());

  final List<Playlist> playlists = [const Playlist(id: 1, name: 'Mix')];

  @override
  Future<Paginated<Playlist>> list({int page = 1, int pageSize = 20}) async =>
      Paginated(count: playlists.length, results: List.of(playlists));

  @override
  Future<Playlist> create({
    required String name,
    String? description,
    bool isPublic = false,
  }) async => Playlist(id: 2, name: name, description: description ?? '');

  @override
  Future<int?> addTrack(int id, String trackId) async => 0;

  @override
  Future<void> removeTrack(int id, String trackId) async {}

  @override
  Future<void> delete(int id) async {}
}

void main() {
  late FakeFavoritesApi favorites;
  late FakePlaylistsApi playlists;
  late ProviderContainer container;

  setUp(() {
    favorites = FakeFavoritesApi([_track('a')]);
    playlists = FakePlaylistsApi();
    container = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(SignedInSession.new),
        favoritesApiProvider.overrideWithValue(favorites),
        playlistsApiProvider.overrideWithValue(playlists),
      ],
    );
    addTearDown(container.dispose);
  });

  test('liked IDs load after sign-in', () async {
    expect(await container.read(likedTracksProvider.future), {'a'});
  });

  test('like updates the set and the favorites list', () async {
    await container.read(likedTracksProvider.future);
    await container.read(favoritesProvider.future);

    await container.read(likedTracksProvider.notifier).toggle(_track('b'));

    expect(container.read(likedTracksProvider).value, {'a', 'b'});
    expect(container.read(favoritesProvider).value!.items.map((t) => t.id), [
      'b',
      'a',
    ]);
  });

  test('failed unlike rolls the heart back and rethrows', () async {
    await container.read(likedTracksProvider.future);
    favorites.failWrites = true;

    await expectLater(
      container.read(likedTracksProvider.notifier).toggle(_track('a')),
      throwsA(isA<AppException>()),
    );
    expect(container.read(likedTracksProvider).value, {'a'});
  });

  test('playlist create, add and remove keep counts in sync', () async {
    await container.read(playlistsProvider.future);
    final notifier = container.read(playlistsProvider.notifier);

    await notifier.create(name: 'New');
    await notifier.addTrack(1, _track('x'));
    await notifier.addTrack(1, _track('y'));
    await notifier.removeTrack(1, _track('x'));

    final items = container.read(playlistsProvider).value!.items;
    expect(items.map((p) => p.name), ['New', 'Mix']);
    expect(items.firstWhere((p) => p.id == 1).trackCount, 1);

    await notifier.delete(2);
    expect(container.read(playlistsProvider).value!.items.map((p) => p.id), [
      1,
    ]);
  });
}
