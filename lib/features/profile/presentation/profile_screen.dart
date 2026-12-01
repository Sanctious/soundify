import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/device_security_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../shared/models/user.dart';
import '../../auth/presentation/session_controller.dart';
import 'widgets/profile_form_sheet.dart';

/// User profile with biometric and device security settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خروج از حساب'),
        content: const Text('آیا می‌خواهید از حساب کاربری خود خارج شوید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(88, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(sessionControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          user.when(
            data: (u) => _UserCard(user: u),
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ListTile(
              leading: const Icon(AppIcons.warningCircle),
              title: const Text('دریافت پروفایل ناموفق بود'),
              trailing: IconButton(
                icon: const Icon(AppIcons.arrowClockwise),
                onPressed: () => ref.invalidate(currentUserProvider),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('امنیت'),
          const _BiometricTile(),
          const _DeviceSecurityCard(),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: AppColors.danger),
            ),
            icon: const Icon(AppIcons.signOut),
            label: const Text('خروج از حساب'),
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.muted,
            borderRadius: AppTheme.borderRadius,
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: (user.avatarUrl?.isNotEmpty ?? false)
              ? CachedNetworkImage(
                  imageUrl: user.avatarUrl!,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => _AvatarPlaceholder(name: user.name),
                )
              : _AvatarPlaceholder(name: user.name),
        ),
        const SizedBox(height: 12),
        Text(user.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          user.email,
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          '@${user.username}',
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 40)),
          onPressed: () => showProfileForm(context, user),
          icon: const Icon(AppIcons.pencilSimple, size: 18),
          label: const Text('ویرایش پروفایل'),
        ),
      ],
    );
  }
}

/// First letter of the user's name, shown when no avatar image is set.
class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty
        ? null
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    return Center(
      child: initial == null
          ? const Icon(AppIcons.userFill, size: 44, color: AppColors.primary)
          : Text(
              initial,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _BiometricTile extends ConsumerStatefulWidget {
  const _BiometricTile();

  @override
  ConsumerState<_BiometricTile> createState() => _BiometricTileState();
}

class _BiometricTileState extends ConsumerState<_BiometricTile> {
  bool _busy = false;

  Future<void> _toggle(bool value) async {
    setState(() => _busy = true);
    final controller = ref.read(biometricEnabledProvider.notifier);
    if (value) {
      final result = await controller.enable();
      if (mounted &&
          result != BiometricResult.success &&
          result != BiometricResult.cancelled) {
        AppSnackbar.error(context, BiometricService.messageFor(result));
      }
    } else {
      await controller.disable();
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(biometricEnabledProvider);
    final available = ref.watch(biometricAvailableProvider).value ?? false;
    return Card(
      child: ListTile(
        leading: const Icon(AppIcons.fingerprint),
        title: const Text('ورود با اثر انگشت یا چهره'),
        subtitle: Text(
          available
              ? 'هنگام باز کردن برنامه هویت شما تأیید می‌شود'
              : 'این دستگاه از ورود بیومتریک پشتیبانی نمی‌کند',
        ),
        enabled: available && !_busy,
        onTap: () => _toggle(!enabled),
        trailing: AppSwitch(
          value: enabled,
          onChanged: available && !_busy ? _toggle : null,
        ),
      ),
    );
  }
}

class _DeviceSecurityCard extends ConsumerWidget {
  const _DeviceSecurityCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(deviceSecurityProvider);
    return Card(
      child: report.when(
        loading: () => const ListTile(
          leading: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          title: Text('در حال بررسی امنیت دستگاه…'),
        ),
        error: (_, _) => const ListTile(
          leading: Icon(AppIcons.warningCircle),
          title: Text('بررسی امنیت دستگاه ممکن نشد'),
        ),
        data: (r) => _DeviceSecurityDetails(report: r),
      ),
    );
  }
}

class _DeviceSecurityDetails extends StatelessWidget {
  const _DeviceSecurityDetails({required this.report});

  final DeviceSecurityReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StatusRow(
          icon: AppIcons.shieldCheck,
          label: 'وضعیت امنیتی دستگاه',
          status: report.isCompromised ? 'ناامن' : 'امن',
          statusColor: report.isCompromised
              ? AppColors.danger
              : AppColors.primary,
          bold: true,
        ),
        const Divider(),
        _StatusRow(
          icon: AppIcons.key,
          label: 'روت (Root)',
          status: report.isRooted ? 'شناسایی شد' : 'شناسایی نشد',
          statusColor: report.isRooted
              ? AppColors.danger
              : AppColors.mutedForeground,
        ),
        _StatusRow(
          icon: AppIcons.deviceMobile,
          label: 'شبیه‌ساز (Emulator)',
          status: report.isEmulator ? 'شناسایی شد' : 'شناسایی نشد',
          statusColor: report.isEmulator
              ? AppColors.danger
              : AppColors.mutedForeground,
        ),
      ],
    );
  }
}

/// Read-only row with an icon, a label and a colored status word.
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.status,
    required this.statusColor,
    this.bold = false,
  });

  final IconData icon;
  final String label;
  final String status;
  final Color statusColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.mutedForeground),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(fontWeight: weight)),
          ),
          Text(
            status,
            style: TextStyle(color: statusColor, fontWeight: weight),
          ),
        ],
      ),
    );
  }
}
