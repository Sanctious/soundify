import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/track.dart';
import '../../../shared/state/paged_controller.dart';
import '../../catalog/data/catalog_providers.dart';

final featuredTracksProvider = FutureProvider<List<Track>>((ref) async {
  final page = await ref.watch(tracksApiProvider).featured(pageSize: 20);
  return page.results;
});

/// Pages through the full catalog, newest first.
class AllTracksController extends PagedController<Track> {
  @override
  Future<Paginated<Track>> fetchPage(int page) =>
      ref.read(tracksApiProvider).list(page: page);
}

final allTracksProvider =
    AsyncNotifierProvider<AllTracksController, PagedList<Track>>(
      AllTracksController.new,
    );
