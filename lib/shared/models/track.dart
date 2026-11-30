/// A playable song as returned by the tracks endpoints.
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.coverUrl,
    required this.duration,
    required this.streamUrl,
    this.isFavorite = false,
  });

  /// Parses a track from the server JSON shape.
  ///
  /// [isFavorite] overrides the payload for lists that omit `is_favorite`.
  factory Track.fromJson(Map<String, dynamic> json, {bool? isFavorite}) =>
      Track(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        album: json['album'] as String? ?? '',
        coverUrl: json['cover_url'] as String? ?? '',
        duration: Duration(seconds: (json['duration'] as num?)?.toInt() ?? 0),
        streamUrl: json['stream_url'] as String? ?? '',
        isFavorite: isFavorite ?? json['is_favorite'] as bool? ?? false,
      );

  final String id;
  final String title;
  final String artist;
  final String album;
  final String coverUrl;
  final Duration duration;
  final String streamUrl;
  final bool isFavorite;

  /// Returns a copy with the given fields replaced.
  Track copyWith({bool? isFavorite}) => Track(
    id: id,
    title: title,
    artist: artist,
    album: album,
    coverUrl: coverUrl,
    duration: duration,
    streamUrl: streamUrl,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  /// Serializes the track back to the server JSON shape.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'album': album,
    'cover_url': coverUrl,
    'duration': duration.inSeconds,
    'stream_url': streamUrl,
    'is_favorite': isFavorite,
  };

  @override
  bool operator ==(Object other) => other is Track && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
