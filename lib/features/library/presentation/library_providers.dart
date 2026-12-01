import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/models/track.dart';
import '../../../shared/state/paged_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/library_providers.dart';

/// IDs of the user's liked tracks; the single source of truth for hearts.
///
/// Toggling updates the set immediately and rolls back if the server rejects
/// the change.
class LikedTracksController extends AsyncNotifier<Set<String>> {
  static const int _maxPages = 10;

  @override
  Future<Set<String>> build() async {
    final status = ref.watch(sessionControllerProvider.select((s) => s.status));
    if (status != SessionStatus.authenticated) return {};
    final api = ref.watch(favoritesApiProvider);
    final ids = <String>{};
    for (var page = 1; page <= _maxPages; page++) {
      final result = await api.list(page: page, pageSize: 50);
      ids.addAll(result.results.map((t) => t.id));
      if (!result.hasMore) break;
    }
    return ids;
  }

  /// Likes or unlikes [track]; rethrows the server error after rolling back.
  Future<void> toggle(Track track) async {
    final current = state.value ?? {};
    final like = !current.contains(track.id);
    state = AsyncData(
      like ? {...current, track.id} : ({...current}..remove(track.id)),
    );
    try {
      final api = ref.read(favoritesApiProvider);
      like ? await api.add(track.id) : await api.remove(track.id);
      ref.read(favoritesProvider.notifier).applyLocal(track, liked: like);
    } on Object {
      if (ref.mounted) state = AsyncData(current);
      rethrow;
    }
  }
}

final likedTracksProvider =
    AsyncNotifierProvider<LikedTracksController, Set<String>>(
      LikedTracksController.new,
    );

/// Liked tracks for the Library tab, most recent first.
class FavoritesController extends PagedController<Track> {
  @override
  Future<PagedList<Track>> build() {
    ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    return super.build();
  }

  @override
  Future<Paginated<Track>> fetchPage(int page) =>
      ref.read(favoritesApiProvider).list(page: page);

  /// Inserts or removes [track] without refetching.
  void applyLocal(Track track, {required bool liked}) {
    final current = state.value;
    if (current == null) return;
    final without = current.items.where((t) => t.id != track.id).toList();
    state = AsyncData(
      current.copyWith(
        items: liked ? [track.copyWith(isFavorite: true), ...without] : without,
      ),
    );
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, PagedList<Track>>(
      FavoritesController.new,
    );

/// The user's playlists with create, edit, delete and track membership actions.
class PlaylistsController extends PagedController<Playlist> {
  @override
  Future<PagedList<Playlist>> build() {
    ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    return super.build();
  }

  @override
  Future<Paginated<Playlist>> fetchPage(int page) =>
      ref.read(playlistsApiProvider).list(page: page);

  /// Creates a playlist and places it first in the list.
  Future<Playlist> create({required String name, String? description}) async {
    final created = await ref
        .read(playlistsApiProvider)
        .create(name: name, description: description);
    _update((items) => [created, ...items]);
    return created;
  }

  /// Renames or re-describes playlist [id].
  Future<void> edit(int id, {required String name, String? description}) async {
    final updated = await ref
        .read(playlistsApiProvider)
        .update(id, name: name, description: description ?? '');
    _replace(
      id,
      (p) => p.copyWith(name: updated.name, description: updated.description),
    );
    ref.invalidate(playlistDetailProvider(id));
  }

  /// Deletes playlist [id].
  Future<void> delete(int id) async {
    await ref.read(playlistsApiProvider).delete(id);
    _update((items) => items.where((p) => p.id != id).toList());
    ref.invalidate(playlistDetailProvider(id));
  }

  /// Appends [track] to playlist [id].
  Future<void> addTrack(int id, Track track) async {
    await ref.read(playlistsApiProvider).addTrack(id, track.id);
    _replace(id, (p) => p.copyWith(trackCount: p.trackCount + 1));
    ref.invalidate(playlistDetailProvider(id));
  }

  /// Removes [track] from playlist [id].
  Future<void> removeTrack(int id, Track track) async {
    await ref.read(playlistsApiProvider).removeTrack(id, track.id);
    _replace(
      id,
      (p) => p.copyWith(trackCount: (p.trackCount - 1).clamp(0, 1 << 30)),
    );
    ref.invalidate(playlistDetailProvider(id));
  }

  void _replace(int id, Playlist Function(Playlist) change) =>
      _update((items) => [for (final p in items) p.id == id ? change(p) : p]);

  void _update(List<Playlist> Function(List<Playlist>) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: change(current.items)));
  }
}

final playlistsProvider =
    AsyncNotifierProvider<PlaylistsController, PagedList<Playlist>>(
      PlaylistsController.new,
    );

final playlistDetailProvider = FutureProvider.family<PlaylistDetail, int>(
  (ref, id) => ref.watch(playlistsApiProvider).get(id),
);
