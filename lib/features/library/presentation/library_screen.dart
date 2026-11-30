import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/state_views.dart';

/// Library tab; playlists and favorites arrive in a later step.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('کتابخانه')),
    body: const EmptyView(
      icon: AppIcons.books,
      title: 'به‌زودی',
      message: 'پلی‌لیست‌ها و علاقه‌مندی‌ها در مراحل بعد اضافه می‌شوند.',
    ),
  );
}
