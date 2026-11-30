import 'track.dart';

/// Playlist metadata as returned by the playlist list and mutation endpoints.
class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description = '',
    this.isPublic = false,
    this.trackCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Parses playlist metadata; timestamps are optional.
  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    isPublic: json['is_public'] as bool? ?? false,
    trackCount: (json['track_count'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  final int id;
  final String name;
  final String description;
  final bool isPublic;
  final int trackCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Returns a copy with the given fields replaced.
  Playlist copyWith({
    String? name,
    String? description,
    bool? isPublic,
    int? trackCount,
  }) => Playlist(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    isPublic: isPublic ?? this.isPublic,
    trackCount: trackCount ?? this.trackCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  bool operator ==(Object other) => other is Playlist && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A playlist with its tracks in playback order.
class PlaylistDetail {
  const PlaylistDetail({required this.playlist, required this.tracks});

  /// Parses metadata and tracks, ordering tracks by their `position`.
  factory PlaylistDetail.fromJson(Map<String, dynamic> json) {
    final items =
        (json['tracks'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .toList()
          ..sort(
            (a, b) => ((a['position'] as num?) ?? 0).compareTo(
              (b['position'] as num?) ?? 0,
            ),
          );
    return PlaylistDetail(
      playlist: Playlist.fromJson(json),
      tracks: items.map(Track.fromJson).toList(growable: false),
    );
  }

  final Playlist playlist;
  final List<Track> tracks;
}
