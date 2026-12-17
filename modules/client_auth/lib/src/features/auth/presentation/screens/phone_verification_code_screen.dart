import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_phone_text.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/phone_verification_finish_x.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_resend_countdown.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Phone verification, step 2: the 6-digit code (BRQ-01 R6, R7, A8, A9).
/// A free number ends the flow as verified; a number of another account
/// opens the link confirmation (A12, AC8).
@RoutePage()
class PhoneVerificationCodeScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const PhoneVerificationCodeScreen({
    required this.phone,
    required this.request,
    super.key,
  });

  final PhoneNumber phone;
  final SmsCodeRequest request;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<PhoneVerificationCodeBloc>(param1: phone, param2: request),
    child: this,
  );

  @override
  State<PhoneVerificationCodeScreen> createState() =>
      _PhoneVerificationCodeScreenState();
}

class _PhoneVerificationCodeScreenState
    extends State<PhoneVerificationCodeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String code) => context.read<PhoneVerificationCodeBloc>().add(
    PhoneVerificationCodeEvent.submitted(code),
  );

  void _resend() => context.read<PhoneVerificationCodeBloc>().add(
    const PhoneVerificationCodeEvent.resendRequested(),
  );

  Future<void> _openLink(BuildContext context, PhoneLinkRequired link) async {
    final bloc = context.read<PhoneVerificationCodeBloc>();
    await context.router.push(PhoneVerificationLinkRoute(link: link));
    if (!bloc.isClosed) {
      bloc.add(const PhoneVerificationCodeEvent.linkStepClosed());
    }
  }

  void _onVerifyChanged(
    BuildContext context,
    PhoneVerificationCodeState state,
  ) {
    switch (state.status) {
      case SuccessStateStatus():
        switch (state.outcome) {
          case PhoneAlreadyVerified():
            context.finishPhoneVerification(verified: true);
          case PhoneVerified():
            DsSnackbar.show(
              context,
              message: context.l10n.phoneVerificationDone,
              tone: DsSnackbarTone.success,
            );
            context.finishPhoneVerification(verified: true);
          case final PhoneLinkRequired link:
            unawaited(_openLink(context, link));
          case null:
            break;
        }
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown under the field; the wrong code is cleared.
          case OtpCodeInvalidFailure() || OtpCodeUnusableFailure():
            _controller.clear();
          default:
            DsSnackbar.show(
              context,
              message: failure.authMessage(context),
              tone: DsSnackbarTone.error,
            );
        }
      default:
        break;
    }
  }

  Future<void> _onResendChanged(
    BuildContext context,
    PhoneVerificationCodeState state,
  ) async {
    switch (state.resendStatus) {
      case SuccessStateStatus():
        _controller.clear();
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown above the resend button.
          case OtpDeliveryFailedFailure():
            break;
          case OtpLimitFailure():
            final router = context.router;
            await AuthOtpLimitSheet.show(
              context,
              failure: failure,
              onRetry: _resend,
              onBack: router.maybePop,
            );
          default:
            DsSnackbar.show(
              context,
              message: failure.authMessage(context),
              tone: DsSnackbarTone.error,
            );
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    return MultiBlocListener(
      listeners: [
        BlocListener<PhoneVerificationCodeBloc, PhoneVerificationCodeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onVerifyChanged,
        ),
        BlocListener<PhoneVerificationCodeBloc, PhoneVerificationCodeState>(
          listenWhen: (previous, current) =>
              previous.resendStatus != current.resendStatus,
          listener: _onResendChanged,
        ),
      ],
      child: BlocBuilder<PhoneVerificationCodeBloc, PhoneVerificationCodeState>(
        builder: (context, state) {
          final failure = switch (state.status) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          };
          final unusable = failure is OtpCodeUnusableFailure;
          final verifying = state.status.isLoading;
          final codeLength = state.request.codeLength;
          return Scaffold(
            appBar: DsAppBar(title: l10n.authCodeTitle),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DsSpacing.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpacing.spacing16,
                  children: [
                    Text(
                      l10n.authCodeSentTo(authPhoneText(state.phone)),
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    DsOtpInput(
                      length: codeLength,
                      label: l10n.authCodeLabel,
                      controller: _controller,
                      autofocus: true,
                      errorText: failure?.codeFieldMessage(context),
                      // The load shows on the Continue button alone; the
                      // field only stops taking digits meanwhile.
                      availability: unusable
                          ? DsFieldAvailability.disabled
                          : verifying
                          ? DsFieldAvailability.readOnly
                          : DsFieldAvailability.enabled,
                      onChanged: (_) => context
                          .read<PhoneVerificationCodeBloc>()
                          .add(const PhoneVerificationCodeEvent.edited()),
                      onCompleted: _submit,
                    ),
                    AuthResendCountdown(
                      availableAt: state.request.resendAvailableAt,
                      sending: state.resendStatus.isLoading,
                      ready: unusable,
                      errorText: switch (state.resendStatus) {
                        ErrorStateStatus(:final failure)
                            when failure is OtpDeliveryFailedFailure =>
                          failure.authMessage(context),
                        _ => null,
                      },
                      onPressed: _resend,
                    ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _controller,
                      builder: (context, value, _) => DsButton(
                        label: l10n.authCodeSubmit,
                        loading: verifying,
                        onPressed: value.text.length == codeLength && !unusable
                            ? () => _submit(value.text)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
