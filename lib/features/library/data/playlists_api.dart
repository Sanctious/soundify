import 'package:dio/dio.dart';

import '../../../core/network/api_guard.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/playlist.dart';

/// Endpoints for creating, editing and filling the user's playlists.
class PlaylistsApi {
  PlaylistsApi(this._dio);

  final Dio _dio;

  /// Lists the user's playlists.
  Future<Paginated<Playlist>> list({int page = 1, int pageSize = 20}) =>
      guardApi(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/playlists',
          queryParameters: {'page': page, 'page_size': pageSize.clamp(1, 50)},
        );
        return Paginated.fromJson(res.data!, Playlist.fromJson);
      });

  /// Creates a playlist named [name].
  Future<Playlist> create({
    required String name,
    String? description,
    bool isPublic = false,
  }) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/playlists',
      data: {
        'name': name.trim(),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        'is_public': isPublic,
      },
    );
    return Playlist.fromJson(res.data!);
  });

  /// Fetches a playlist with its ordered tracks.
  Future<PlaylistDetail> get(int id) => guardApi(() async {
    final res = await _dio.get<Map<String, dynamic>>('/playlists/$id');
    return PlaylistDetail.fromJson(res.data!);
  });

  /// Updates only the provided fields of playlist [id].
  Future<Playlist> update(
    int id, {
    String? name,
    String? description,
    bool? isPublic,
  }) => guardApi(() async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/playlists/$id',
      data: {
        if (name != null) 'name': name.trim(),
        if (description != null) 'description': description.trim(),
        'is_public': ?isPublic,
      },
    );
    return Playlist.fromJson(res.data!);
  });

  /// Permanently deletes playlist [id].
  Future<void> delete(int id) =>
      guardApi(() => _dio.delete<dynamic>('/playlists/$id'));

  /// Appends [trackId] to playlist [id] and returns its position.
  Future<int?> addTrack(int id, String trackId) => guardApi(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/playlists/$id/tracks',
      data: {'track_id': trackId},
    );
    return (res.data?['position'] as num?)?.toInt();
  });

  /// Removes [trackId] from playlist [id].
  Future<void> removeTrack(int id, String trackId) =>
      guardApi(() => _dio.delete<dynamic>('/playlists/$id/tracks/$trackId'));
}
