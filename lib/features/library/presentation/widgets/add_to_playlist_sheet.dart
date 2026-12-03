import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../shared/models/playlist.dart';
import '../../../../shared/models/track.dart';
import '../library_providers.dart';
import 'playlist_form_sheet.dart';

/// Lets the user pick a playlist (or create one) to add [track] to.
Future<void> showAddToPlaylistSheet(BuildContext context, Track track) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) => _AddToPlaylistSheet(host: context, track: track),
  );
}

class _AddToPlaylistSheet extends ConsumerWidget {
  const _AddToPlaylistSheet({required this.host, required this.track});

  final BuildContext host;
  final Track track;

  Future<void> _add(BuildContext context, WidgetRef ref, Playlist p) async {
    final playlists = ref.read(playlistsProvider.notifier);
    Navigator.pop(context);
    await _addFromHost(playlists, p);
  }

  /// Adds [track] using [playlists] read before the sheet closed, since this
  /// sheet's ref is disposed once it is popped.
  Future<void> _addFromHost(PlaylistsController playlists, Playlist p) async {
    try {
      await playlists.addTrack(p.id, track);
      if (host.mounted) AppSnackbar.info(host, 'به «${p.name}» اضافه شد.');
    } on Object catch (e) {
      if (host.mounted) AppSnackbar.error(host, e);
    }
  }

  Future<void> _createAndAdd(BuildContext context, WidgetRef ref) async {
    final playlists = ref.read(playlistsProvider.notifier);
    Navigator.pop(context);
    final created = await showPlaylistForm(host);
    if (created != null) await _addFromHost(playlists, created);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'افزودن به پلی‌لیست',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            ListTile(
              leading: const Icon(AppIcons.plus, color: AppColors.primary),
              title: const Text('پلی‌لیست جدید'),
              onTap: () => _createAndAdd(context, ref),
            ),
            const Divider(),
            Flexible(
              child: playlists.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingView(),
                ),
                error: (e, _) => ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(playlistsProvider),
                ),
                data: (paged) => paged.items.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'هنوز پلی‌لیستی نساخته‌اید.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.mutedForeground),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final p in paged.items)
                            ListTile(
                              leading: const Icon(AppIcons.playlist),
                              title: Text(p.name),
                              subtitle: Text(
                                toPersianDigits('${p.trackCount} آهنگ'),
                              ),
                              onTap: () => _add(context, ref, p),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
