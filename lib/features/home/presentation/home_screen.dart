import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/track.dart';
import '../../../shared/state/paged_controller.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/now_playing_bars.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../auth/presentation/biometric_offer.dart';
import '../../auth/presentation/session_controller.dart';
import '../../player/presentation/player_providers.dart';
import 'home_providers.dart';

/// Landing tab with featured tracks and the full catalog.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => maybeOfferBiometric(context, ref),
    );
  }

  Future<void> _refresh() => Future.wait([
    ref.refresh(featuredTracksProvider.future),
    ref.read(allTracksProvider.notifier).refresh(),
  ]);

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 600) {
      ref.read(allTracksProvider.notifier).loadMore();
    }
    return false;
  }

  void _play(List<Track> tracks, int index) =>
      ref.read(playbackControllerProvider).playQueue(tracks, index);

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final all = ref.watch(allTracksProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                    child: Text(
                      user == null ? 'Soundify' : 'سلام، ${user.name}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: _SectionHeader('منتخب‌ها')),
                SliverToBoxAdapter(child: _FeaturedRow(onPlay: _play)),
                const SliverToBoxAdapter(child: _SectionHeader('همه آهنگ‌ها')),
                ...all.when(
                  loading: () => [
                    const SliverToBoxAdapter(child: LoadingView()),
                  ],
                  error: (e, _) => [
                    SliverToBoxAdapter(
                      child: ErrorView(
                        error: e,
                        onRetry: () => ref.invalidate(allTracksProvider),
                      ),
                    ),
                  ],
                  data: (paged) => paged.items.isEmpty
                      ? [
                          const SliverToBoxAdapter(
                            child: EmptyView(
                              icon: AppIcons.musicNotes,
                              title: 'آهنگی پیدا نشد',
                            ),
                          ),
                        ]
                      : [
                          SliverList.builder(
                            itemCount: paged.items.length,
                            itemBuilder: (context, i) => TrackTile(
                              track: paged.items[i],
                              onTap: () => _play(paged.items, i),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: _LoadMoreFooter(
                              paged: paged,
                              onRetry: () => ref
                                  .read(allTracksProvider.notifier)
                                  .loadMore(),
                            ),
                          ),
                        ],
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 24 + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FeaturedRow extends ConsumerWidget {
  const _FeaturedRow({required this.onPlay});

  final void Function(List<Track> tracks, int index) onPlay;

  static const double _cover = 140;
  static const double _height = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredTracksProvider);
    return SizedBox(
      height: _height,
      child: featured.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(featuredTracksProvider),
        ),
        data: (tracks) => tracks.isEmpty
            ? const EmptyView(
                icon: AppIcons.musicNotes,
                title: 'فعلاً آهنگ منتخبی نیست',
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: tracks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _FeaturedCard(
                  track: tracks[i],
                  size: _cover,
                  onTap: () => onPlay(tracks, i),
                ),
              ),
      ),
    );
  }
}

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard({
    required this.track,
    required this.size,
    required this.onTap,
  });

  final Track track;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent = ref.watch(
      currentTrackProvider.select((t) => t.value?.id == track.id),
    );
    final playing = ref.watch(
      playerStateProvider.select((s) => s.value?.playing ?? false),
    );
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CoverImage(url: track.coverUrl, size: size, radius: 6),
                if (isCurrent)
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: NowPlayingBars(playing: playing, size: 14),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: isCurrent ? AppColors.primary : null,
              ),
            ),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.paged, required this.onRetry});

  final PagedList<Track> paged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (paged.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (paged.loadMoreError != null) {
      return Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(AppIcons.arrowClockwise, size: 18),
          label: const Text('بارگذاری ادامه لیست ناموفق بود. تلاش مجدد'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
