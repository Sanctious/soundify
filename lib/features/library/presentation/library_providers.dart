import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/playlist.dart';
import '../../../shared/models/track.dart';
import '../../../shared/state/paged_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/library_providers.dart';

/// IDs of the user's liked tracks; the single source of truth for hearts.
///
/// Toggling updates the set immediately; requests for the same track are sent
/// in tap order so the server ends on the last toggle, and a failed request
/// rolls back only when no newer toggle for that track is pending.
class LikedTracksController extends AsyncNotifier<Set<String>> {
  static const int _maxPages = 10;

  final _queues = <String, Future<void>>{};
  final _latest = <String, int>{};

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
  Future<void> toggle(Track track) {
    final current = state.value ?? {};
    final like = !current.contains(track.id);
    state = AsyncData(
      like ? {...current, track.id} : ({...current}..remove(track.id)),
    );
    final ticket = (_latest[track.id] ?? 0) + 1;
    _latest[track.id] = ticket;
    final previous = _queues[track.id] ?? Future<void>.value();
    final run = previous
        .catchError((Object _) {})
        .then((_) => _send(track, like, ticket));
    _queues[track.id] = run;
    ref.read(likePendingProvider.notifier).mark(track.id, pending: true);
    run.whenComplete(() {
      if (_latest[track.id] != ticket) return;
      _queues.remove(track.id);
      if (ref.mounted) {
        ref.read(likePendingProvider.notifier).mark(track.id, pending: false);
      }
    }).ignore();
    return run;
  }

  Future<void> _send(Track track, bool like, int ticket) async {
    try {
      final api = ref.read(favoritesApiProvider);
      like ? await api.add(track.id) : await api.remove(track.id);
      if (ref.mounted) {
        ref.read(favoritesProvider.notifier).applyLocal(track, liked: like);
      }
    } on Object {
      if (ref.mounted && _latest[track.id] == ticket) {
        final ids = {...?state.value};
        like ? ids.remove(track.id) : ids.add(track.id);
        state = AsyncData(ids);
      }
      rethrow;
    }
  }

  /// Marks [ids] as liked after the server listed them as favourites, unless a
  /// toggle for that track is still in flight.
  void markLiked(Iterable<String> ids) {
    final current = state.value;
    if (current == null) return;
    final fresh = ids.where((id) => !current.contains(id) && !_isPending(id));
    if (fresh.isEmpty) return;
    state = AsyncData({...current, ...fresh});
  }

  bool _isPending(String id) => _queues.containsKey(id);
}

final likedTracksProvider =
    AsyncNotifierProvider<LikedTracksController, Set<String>>(
      LikedTracksController.new,
    );

/// IDs of tracks whose like or unlike request has not finished yet.
class LikePendingController extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  /// Adds or removes [id] from the pending set.
  void mark(String id, {required bool pending}) {
    if (state.contains(id) == pending) return;
    state = pending ? {...state, id} : ({...state}..remove(id));
  }
}

final likePendingProvider =
    NotifierProvider<LikePendingController, Set<String>>(
      LikePendingController.new,
    );

/// Liked tracks for the Library tab, most recent first.
class FavoritesController extends PagedController<Track> {
  @override
  Future<PagedList<Track>> build() {
    ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    return super.build();
  }

  @override
  Future<Paginated<Track>> fetchPage(int page) async {
    final result = await ref.read(favoritesApiProvider).list(page: page);
    ref
        .read(likedTracksProvider.notifier)
        .markLiked(result.results.map((t) => t.id));
    return result;
  }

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
