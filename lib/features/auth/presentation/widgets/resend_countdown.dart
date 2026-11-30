import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/utils/digits.dart';

/// Countdown that enables a resend action once [cooldown] has elapsed.
///
/// [onResend] sends a new code and returns the next cooldown, or null on failure.
class ResendCountdown extends StatefulWidget {
  const ResendCountdown({
    super.key,
    required this.cooldown,
    required this.onResend,
  });

  final Duration cooldown;

  final Future<Duration?> Function() onResend;

  @override
  State<ResendCountdown> createState() => _ResendCountdownState();
}

class _ResendCountdownState extends State<ResendCountdown> {
  Timer? _timer;
  late int _remaining;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _start(widget.cooldown);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(Duration cooldown) {
    _timer?.cancel();
    setState(() => _remaining = cooldown.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) t.cancel();
      setState(() => _remaining--);
    });
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    final next = await widget.onResend();
    if (!mounted) return;
    setState(() => _sending = false);
    if (next != null) _start(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_remaining > 0) {
      final m = (_remaining ~/ 60).toString();
      final s = (_remaining % 60).toString().padLeft(2, '0');
      return Text(
        'ارسال مجدد کد تا ${toPersianDigits('$m:$s')}',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return TextButton(
      onPressed: _sending ? null : _resend,
      child: Text(_sending ? 'در حال ارسال…' : 'ارسال مجدد کد'),
    );
  }
}
