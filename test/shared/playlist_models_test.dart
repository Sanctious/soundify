import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/shared/models/playlist.dart';

import '../support/recording_adapter.dart';

void main() {
  test('Playlist parses metadata and server timestamps', () {
    final p = Playlist.fromJson({
      'id': 3,
      'name': 'Road Trip',
      'description': 'Driving songs',
      'is_public': true,
      'track_count': 2,
      'created_at': '2026-11-13 12:00:00',
    });
    expect(p.id, 3);
    expect(p.isPublic, isTrue);
    expect(p.trackCount, 2);
    expect(p.createdAt, DateTime(2026, 11, 13, 12));
    expect(p.updatedAt, isNull);
  });

  test('PlaylistDetail orders tracks by position', () {
    final d = PlaylistDetail.fromJson({
      'id': 1,
      'name': 'Mix',
      'track_count': 3,
      'tracks': [
        trackJson('c', position: 2),
        trackJson('a', position: 0),
        trackJson('b', position: 1),
      ],
    });
    expect(d.playlist.name, 'Mix');
    expect(d.tracks.map((t) => t.id), ['a', 'b', 'c']);
  });
}
