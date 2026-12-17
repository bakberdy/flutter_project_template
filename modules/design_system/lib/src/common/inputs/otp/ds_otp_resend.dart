import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Status` of `Shared/OTP/Resend`.
enum DsOtpResendStatus {
  /// Waiting for the next allowed send; the button is disabled and shows
  /// the remaining time.
  cooldown,

  /// The code can be sent again.
  ready,

  /// The request is running; the button shows its spinner.
  sending,

  /// The last send failed; the message shows above the button.
  error,
}

/// `Shared/OTP/Resend`: a Medium Text button to send the code again, at the
/// start of a row that fills its parent.
///
/// Taps reach [onPressed] only in [DsOtpResendStatus.ready] and
/// [DsOtpResendStatus.error]. The countdown, throttling and expiry belong
/// to the caller, which formats [cooldownLabel].
class DsOtpResend extends StatelessWidget {
  const DsOtpResend({
    required this.status,
    required this.label,
    required this.cooldownLabel,
    required this.onPressed,
    this.errorText,
    super.key,
  }) : assert(
         status != DsOtpResendStatus.error ||
             (errorText != null && errorText != ''),
         'The error status needs its message',
       );

  final DsOtpResendStatus status;

  /// Button label when the code can be sent, for example «Send again».
  final String label;

  /// Button label during the cooldown, for example «Resend in 00:30».
  final String cooldownLabel;

  final VoidCallback? onPressed;

  /// Figma `Error Message`, shown in [DsOtpResendStatus.error].
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final errorText = this.errorText;
    final tappable =
        status == DsOtpResendStatus.ready || status == DsOtpResendStatus.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      // The text-entry root gap; Figma stacks them with no gap, so the
      // message touched the button frame.
      spacing: DsSpacing.spacing8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (status == DsOtpResendStatus.error && errorText != null)
          Semantics(
            liveRegion: true,
            child: Text(
              errorText,
              style: context.dsText.bodySmall?.copyWith(
                color: context.dsColors.error,
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DsButton(
            type: DsButtonType.text,
            // Figma `Shared/OTP/Resend` hugs its label.
            expand: false,
            label: status == DsOtpResendStatus.cooldown ? cooldownLabel : label,
            loading: status == DsOtpResendStatus.sending,
            onPressed: tappable || status == DsOtpResendStatus.sending
                ? onPressed
                : null,
          ),
        ),
      ],
    );
  }
}
