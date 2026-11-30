import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/models/track.dart';
import '../../../shared/widgets/track_tile.dart';
import '../../player/presentation/player_providers.dart';
import 'search_providers.dart';

/// Live track search by title, artist or album with recent searches.
///
/// While a newer query loads, the previous results stay visible under a thin
/// progress bar.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    ref.read(searchQueryProvider.notifier).onInput(value);
  }

  void _submit(String value) {
    ref.read(searchQueryProvider.notifier).submit(value);
    ref.read(recentSearchesProvider.notifier).add(value);
  }

  void _useRecent(String query) {
    _text.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _submit(query);
    _focus.unfocus();
    setState(() {});
  }

  void _clear() {
    _text.clear();
    ref.read(searchQueryProvider.notifier).submit('');
    _focus.requestFocus();
    setState(() {});
  }

  void _play(List<Track> tracks, int index) {
    ref.read(recentSearchesProvider.notifier).add(_text.text);
    ref.read(playbackControllerProvider).playQueue(tracks, index);
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final typed = _text.text.trim();
    final busy =
        typed.isNotEmpty &&
        (typed != query || ref.watch(searchResultsProvider).isLoading);
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _SearchField(
              controller: _text,
              focusNode: _focus,
              onChanged: _onChanged,
              onSubmitted: _submit,
              onClear: _clear,
            ),
          ),
          SizedBox(
            height: 2,
            child: busy ? const LinearProgressIndicator(minHeight: 2) : null,
          ),
          Expanded(
            child: typed.isEmpty
                ? _RecentSearches(onSelect: _useRecent)
                : _Results(query: query, onPlay: _play),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: 'نام آهنگ، خواننده یا آلبوم',
        prefixIcon: const Icon(AppIcons.magnifyingGlass, size: 20),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'پاک کردن',
                visualDensity: VisualDensity.compact,
                onPressed: onClear,
                icon: const Icon(AppIcons.x, size: 18),
              ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppTheme.borderRadius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppTheme.borderRadius,
          borderSide: BorderSide(color: AppColors.borderStrong),
        ),
      ),
    );
  }
}

class _RecentSearches extends ConsumerWidget {
  const _RecentSearches({required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) {
      return const EmptyView(
        icon: AppIcons.magnifyingGlass,
        title: 'جست‌وجو در Soundify',
        message: 'نام آهنگ، خواننده یا آلبوم را بنویسید.',
      );
    }
    return ListView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            'جست‌وجوهای اخیر',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: AppColors.mutedForeground),
          ),
        ),
        for (final q in recent)
          ListTile(
            leading: const Icon(AppIcons.clock, size: 20),
            title: Text(q),
            onTap: () => onSelect(q),
            trailing: IconButton(
              tooltip: 'حذف',
              icon: const Icon(AppIcons.x, size: 18),
              onPressed: () =>
                  ref.read(recentSearchesProvider.notifier).remove(q),
            ),
          ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query, required this.onPlay});

  final String query;
  final void Function(List<Track> tracks, int index) onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return results.when(
      skipLoadingOnReload: true,
      loading: () =>
          const Align(alignment: Alignment(0, -0.6), child: LoadingView()),
      error: (e, _) => ErrorView(
        error: e,
        onRetry: () => ref.invalidate(searchResultsProvider),
      ),
      data: (paged) {
        if (query.isEmpty) return const SizedBox.shrink();
        if (paged.items.isEmpty) {
          return EmptyView(
            icon: AppIcons.musicNotes,
            title: 'نتیجه‌ای برای «$query» پیدا نشد',
            message: 'املای کلمه را بررسی کنید یا عبارت دیگری را امتحان کنید.',
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 600) {
              ref.read(searchResultsProvider.notifier).loadMore();
            }
            return false;
          },
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: bottom + 16),
            itemCount: paged.items.length + (paged.loadingMore ? 1 : 0),
            itemBuilder: (context, i) {
              if (i == paged.items.length) {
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
              return TrackTile(
                track: paged.items[i],
                onTap: () => onPlay(paged.items, i),
              );
            },
          ),
        );
      },
    );
  }
}
