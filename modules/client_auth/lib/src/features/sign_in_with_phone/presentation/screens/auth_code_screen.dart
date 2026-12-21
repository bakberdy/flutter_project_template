import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_phone_text.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/extensions/sign_in_outcome_navigation_x.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_resend_countdown.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/blocs/auth_code/auth_code_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in, step 2: the 6-digit SMS code. A sign-in closes the flow; a new
/// number opens the registration.
@RoutePage()
class AuthCodeScreen extends StatefulWidget implements AutoRouteWrapper {
  const AuthCodeScreen({required this.phone, required this.request, super.key});

  final PhoneNumber phone;
  final SmsCodeRequest request;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<AuthCodeBloc>(param1: phone, param2: request),
    child: this,
  );

  @override
  State<AuthCodeScreen> createState() => _AuthCodeScreenState();
}

class _AuthCodeScreenState extends State<AuthCodeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<AuthCodeBloc>().add(const AuthCodeEvent.submitted());

  void _resend() =>
      context.read<AuthCodeBloc>().add(const AuthCodeEvent.resendRequested());

  void _onVerifyChanged(BuildContext context, AuthCodeState state) {
    switch (state.status) {
      case SuccessStateStatus():
        if (state.outcome case final outcome?) {
          context.routeSignInOutcome(outcome);
        }
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown under the field; the wrong code is cleared.
          case OtpCodeInvalidFailure() || OtpCodeUnusableFailure():
            _controller.clear();
          default:
            if (context.openDeletionPending(failure)) return;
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
    AuthCodeState state,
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
        BlocListener<AuthCodeBloc, AuthCodeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onVerifyChanged,
        ),
        BlocListener<AuthCodeBloc, AuthCodeState>(
          listenWhen: (previous, current) =>
              previous.resendStatus != current.resendStatus,
          listener: _onResendChanged,
        ),
      ],
      child: BlocBuilder<AuthCodeBloc, AuthCodeState>(
        builder: (context, state) {
          final phone = state.phone;
          return Scaffold(
            appBar: DsAppBar(title: l10n.authCodeTitle),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DsSpacing.spacing16),
                child: DsContentWidth.form(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: DsSpacing.spacing16,
                    children: [
                      Text(
                        l10n.authCodeSentTo(authPhoneText(phone)),
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      DsOtpInput(
                        length: state.request.codeLength,
                        label: l10n.authCodeLabel,
                        controller: _controller,
                        autofocus: true,
                        errorText: state.code.failure?.codeFieldMessage(
                          context,
                        ),
                        // The load shows on the Continue button alone; the
                        // field only stops taking digits meanwhile.
                        availability: !state.code.enabled
                            ? DsFieldAvailability.disabled
                            : state.submitButton.isLoading
                            ? DsFieldAvailability.readOnly
                            : DsFieldAvailability.enabled,
                        onChanged: (text) => context.read<AuthCodeBloc>().add(
                          AuthCodeEvent.codeChanged(text),
                        ),
                        onCompleted: (_) => _submit(),
                      ),
                      AuthResendCountdown(
                        key: ValueKey(state.request.resendAvailableAt),
                        availableAt: state.request.resendAvailableAt,
                        resendButton: state.resendButton,
                        ready: !state.code.enabled,
                        errorText: switch (state.resendStatus) {
                          ErrorStateStatus(:final failure)
                              when failure is OtpDeliveryFailedFailure =>
                            failure.authMessage(context),
                          _ => null,
                        },
                        onPressed: _resend,
                      ),
                      DsButton(
                        label: l10n.authCodeSubmit,
                        loading: state.submitButton.isLoading,
                        onPressed: state.submitButton.isEnabled
                            ? _submit
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
