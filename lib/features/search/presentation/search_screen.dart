import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/state_views.dart';

/// Search tab; live search arrives in the next step.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('جست‌وجو')),
    body: const EmptyView(
      icon: AppIcons.magnifyingGlass,
      title: 'به‌زودی',
      message: 'جست‌وجوی آهنگ و خواننده در مرحله بعد اضافه می‌شود.',
    ),
  );
}
