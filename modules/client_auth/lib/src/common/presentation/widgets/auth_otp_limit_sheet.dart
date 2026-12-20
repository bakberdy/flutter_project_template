import 'dart:async';

import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The OTP-limit state in a `DsBottomSheet`: the
/// exact retry time and a countdown to it; Retry is enabled once it
/// passes, Back returns to the phone number.
class AuthOtpLimitSheet extends StatefulWidget {
  const AuthOtpLimitSheet({
    required this.failure,
    required this.onRetry,
    required this.onBack,
    super.key,
  });

  final OtpLimitFailure failure;

  /// Requests a code again; the sheet is closed first.
  final VoidCallback onRetry;

  /// Returns to the phone number; the sheet is closed first.
  final VoidCallback onBack;

  /// Opens the sheet over the whole app.
  static Future<void> show(
    BuildContext context, {
    required OtpLimitFailure failure,
    required VoidCallback onRetry,
    required VoidCallback onBack,
  }) => DsBottomSheet.show<void>(
    context,
    useRootNavigator: true,
    builder: (_) => DsBottomSheet<void>(
      showClose: false,
      child: AuthOtpLimitSheet(
        failure: failure,
        onRetry: onRetry,
        onBack: onBack,
      ),
    ),
  );

  @override
  State<AuthOtpLimitSheet> createState() => _AuthOtpLimitSheetState();
}

class _AuthOtpLimitSheetState extends State<AuthOtpLimitSheet> {
  Timer? _timer;

  Duration get _remaining => widget.failure.retryAt.difference(clock.now());

  @override
  void initState() {
    super.initState();
    if (_remaining > Duration.zero) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remaining <= Duration.zero) timer.cancel();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close(VoidCallback then) {
    Navigator.of(context).pop();
    then();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = widget.failure;
    final time = authClockTime(context, failure.retryAt);
    final remaining = _remaining;
    final ready = remaining <= Duration.zero;
    return OtpLimitDialog(
      title: l10n.authLimitTitle,
      message: switch (failure) {
        OtpNumberLimitReachedFailure() => l10n.authLimitNumberMessage(time),
        OtpDeviceLimitReachedFailure() => l10n.authLimitDeviceMessage(time),
        OtpResendTooEarlyFailure() => l10n.authLimitTooEarlyMessage(time),
      },
      timer: ready
          ? l10n.authLimitReady
          : l10n.authLimitTimer(authCountdown(remaining)),
      retryButton: ButtonStatus.fromEnabled(enabled: ready),
      retryLabel: l10n.authLimitRetry,
      onRetry: () => _close(widget.onRetry),
      backLabel: l10n.authLimitBack,
      onBack: () => _close(widget.onBack),
    );
  }
}
