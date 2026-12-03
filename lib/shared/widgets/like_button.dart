import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../features/library/presentation/library_providers.dart';
import '../models/track.dart';

/// Heart toggle that likes or unlikes [track], showing a spinner and ignoring
/// taps while the request is in flight.
class LikeButton extends ConsumerWidget {
  const LikeButton({super.key, required this.track, this.size = 22});

  final Track track;
  final double size;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(likedTracksProvider.notifier).toggle(track);
    } on Object catch (e) {
      if (context.mounted) AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(
      likedTracksProvider.select((s) => s.value?.contains(track.id) ?? false),
    );
    final pending = ref.watch(
      likePendingProvider.select((s) => s.contains(track.id)),
    );
    return IconButton(
      tooltip: liked ? 'حذف از علاقه‌مندی‌ها' : 'افزودن به علاقه‌مندی‌ها',
      onPressed: pending ? null : () => _toggle(context, ref),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: Tween(begin: 0.6, end: 1.0).animate(animation),
          child: child,
        ),
        child: pending
            ? SizedBox.square(
                key: const ValueKey('pending'),
                dimension: size,
                child: Padding(
                  padding: EdgeInsets.all(size * 0.15),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: liked ? AppColors.danger : AppColors.mutedForeground,
                  ),
                ),
              )
            : Icon(
                liked ? AppIcons.heartFill : AppIcons.heart,
                key: ValueKey(liked),
                size: size,
                color: liked ? AppColors.danger : AppColors.mutedForeground,
              ),
      ),
    );
  }
}
