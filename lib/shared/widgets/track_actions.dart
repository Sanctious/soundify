import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../features/library/presentation/library_providers.dart';
import '../../features/library/presentation/widgets/add_to_playlist_sheet.dart';
import '../models/track.dart';
import 'cover_image.dart';

/// Opens the action sheet for [track]: like, add to playlist and, when
/// [onRemove] is given, removal from the current playlist.
Future<void> showTrackActions(
  BuildContext context,
  Track track, {
  VoidCallback? onRemove,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) =>
        _TrackActionsSheet(host: context, track: track, onRemove: onRemove),
  );
}

class _TrackActionsSheet extends ConsumerWidget {
  const _TrackActionsSheet({
    required this.host,
    required this.track,
    this.onRemove,
  });

  final BuildContext host;
  final Track track;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(
      likedTracksProvider.select((s) => s.value?.contains(track.id) ?? false),
    );
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: CoverImage(url: track.coverUrl, size: 44),
            title: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              liked ? AppIcons.heartFill : AppIcons.heart,
              color: liked ? AppColors.danger : null,
            ),
            title: Text(
              liked ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
            ),
            onTap: () async {
              Navigator.pop(context);
              try {
                await ref.read(likedTracksProvider.notifier).toggle(track);
              } on Object catch (e) {
                if (host.mounted) AppSnackbar.error(host, e);
              }
            },
          ),
          ListTile(
            leading: const Icon(AppIcons.musicNotesPlus),
            title: const Text('افزودن به پلی‌لیست'),
            onTap: () {
              Navigator.pop(context);
              showAddToPlaylistSheet(host, track);
            },
          ),
          if (onRemove != null)
            ListTile(
              leading: const Icon(
                AppIcons.minusCircle,
                color: AppColors.danger,
              ),
              title: const Text(
                'حذف از این پلی‌لیست',
                style: TextStyle(color: AppColors.danger),
              ),
              onTap: () {
                Navigator.pop(context);
                onRemove!();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
