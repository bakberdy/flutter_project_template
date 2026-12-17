import 'dart:async';

import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:clock/clock.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/OTP/Resend` with its countdown: disabled until [availableAt]
/// (resend after 60 s, BRQ-01 R7, AC6), then ready.
class AuthResendCountdown extends StatefulWidget {
  const AuthResendCountdown({
    required this.availableAt,
    required this.onPressed,
    this.sending = false,
    this.ready = false,
    this.errorText,
    super.key,
  });

  /// From when a new code may be requested (server time).
  final DateTime availableAt;

  final VoidCallback onPressed;

  /// A new code is being requested.
  final bool sending;

  /// Ready regardless of the countdown, for example once the code can no
  /// longer be used (A8, A9).
  final bool ready;

  /// The last send failed.
  final String? errorText;

  @override
  State<AuthResendCountdown> createState() => _AuthResendCountdownState();
}

class _AuthResendCountdownState extends State<AuthResendCountdown> {
  Timer? _timer;

  Duration get _remaining => widget.availableAt.difference(clock.now());

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(AuthResendCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.availableAt != widget.availableAt) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    if (_remaining <= Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= Duration.zero) timer.cancel();
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = _remaining;
    final errorText = widget.errorText;
    final status = widget.sending
        ? DsOtpResendStatus.sending
        : errorText != null
        ? DsOtpResendStatus.error
        : widget.ready || remaining <= Duration.zero
        ? DsOtpResendStatus.ready
        : DsOtpResendStatus.cooldown;
    return DsOtpResend(
      status: status,
      label: l10n.authResend,
      cooldownLabel: l10n.authResendIn(authCountdown(remaining)),
      errorText: errorText,
      onPressed: widget.onPressed,
    );
  }
}
