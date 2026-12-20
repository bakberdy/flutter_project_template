import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/blocs/countdown/countdown_bloc.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The OTP-limit state in a `DsBottomSheet`: the
/// exact retry time and a countdown to it; Retry is enabled once it
/// passes, Back returns to the phone number.
class AuthOtpLimitSheet extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<CountdownBloc>(param1: failure.retryAt)
          ..add(const CountdownEvent.started()),
    child: BlocBuilder<CountdownBloc, CountdownState>(
      builder: (context, state) {
        final l10n = context.l10n;
        final time = authClockTime(context, failure.retryAt);
        void close(VoidCallback then) {
          Navigator.of(context).pop();
          then();
        }

        return OtpLimitDialog(
          title: l10n.authLimitTitle,
          message: switch (failure) {
            OtpNumberLimitReachedFailure() => l10n.authLimitNumberMessage(time),
            OtpDeviceLimitReachedFailure() => l10n.authLimitDeviceMessage(time),
            OtpResendTooEarlyFailure() => l10n.authLimitTooEarlyMessage(time),
          },
          timer: state.actionButton.isEnabled
              ? l10n.authLimitReady
              : l10n.authLimitTimer(authCountdown(state.countdown.remaining)),
          retryButton: state.actionButton,
          retryLabel: l10n.authLimitRetry,
          onRetry: () => close(onRetry),
          backLabel: l10n.authLimitBack,
          onBack: () => close(onBack),
        );
      },
    ),
  );
}
