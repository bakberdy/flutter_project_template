import 'package:client_auth/src/common/presentation/blocs/countdown/countdown_bloc.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// `Shared/OTP/Resend` with its countdown: disabled until [availableAt],
/// then ready. Its own `CountdownBloc` ticks; give it a key of
/// [availableAt] so that a new code starts a new countdown.
class AuthResendCountdown extends StatelessWidget {
  const AuthResendCountdown({
    required this.availableAt,
    required this.resendButton,
    required this.onPressed,
    this.ready = false,
    this.errorText,
    super.key,
  });

  /// From when a new code may be requested (server time).
  final DateTime availableAt;

  /// "Send a new code" of the screen's Bloc: loading while it is sent.
  final ButtonStatus resendButton;

  final VoidCallback onPressed;

  /// Ready regardless of the countdown, for example once the code can no
  /// longer be used.
  final bool ready;

  /// The last send failed.
  final String? errorText;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<CountdownBloc>(param1: availableAt)
          ..add(const CountdownEvent.started()),
    child: BlocBuilder<CountdownBloc, CountdownState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final errorText = this.errorText;
        final status = resendButton.isLoading
            ? DsOtpResendStatus.sending
            : errorText != null
            ? DsOtpResendStatus.error
            : ready || state.actionButton.isEnabled
            ? DsOtpResendStatus.ready
            : DsOtpResendStatus.cooldown;
        return DsOtpResend(
          status: status,
          label: l10n.authResend,
          cooldownLabel: l10n.authResendIn(
            authCountdown(state.countdown.remaining),
          ),
          errorText: errorText,
          onPressed: onPressed,
        );
      },
    ),
  );
}
