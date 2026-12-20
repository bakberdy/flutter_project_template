import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/extensions/phone_verification_finish_x.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_bottom_action.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_country_picker.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Phone verification, step 1: the number, with the default country
/// preselected. A number the account has verified already ends the flow as
/// verified
@RoutePage()
class PhoneVerificationPhoneScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const PhoneVerificationPhoneScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<PhoneVerificationPhoneBloc>(),
    child: this,
  );

  @override
  State<PhoneVerificationPhoneScreen> createState() =>
      _PhoneVerificationPhoneScreenState();
}

class _PhoneVerificationPhoneScreenState
    extends State<PhoneVerificationPhoneScreen> {
  final TextEditingController _controller = TextEditingController();
  DsCountry _country = DsCountry.forRegion(
    WidgetsBinding.instance.platformDispatcher.locale.countryCode,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PhoneNumber get _phone => PhoneNumber(
    dialCode: _country.dialCode,
    nationalNumber: _country.nationalDigits(_controller.text),
    nationalLength: _country.nationalLength,
  );

  void _submit() => context.read<PhoneVerificationPhoneBloc>().add(
    PhoneVerificationPhoneEvent.submitted(_phone),
  );

  void _edited() => context.read<PhoneVerificationPhoneBloc>().add(
    const PhoneVerificationPhoneEvent.edited(),
  );

  Future<void> _pickCountry() async {
    final picked = await pickAuthCountry(context, selected: _country);
    if (picked == null || picked == _country || !mounted) return;
    setState(() => _country = picked);
    _edited();
  }

  Future<void> _onStateChanged(
    BuildContext context,
    PhoneVerificationPhoneState state,
  ) async {
    switch (state.status) {
      case SuccessStateStatus():
        final phone = state.phone;
        switch (state.outcome) {
          case PhoneCodeAlreadyVerified():
            context.finishPhoneVerification(verified: true);
          case PhoneCodeSent(:final request) when phone != null:
            final bloc = context.read<PhoneVerificationPhoneBloc>();
            await context.router.push(
              PhoneVerificationCodeRoute(phone: phone, request: request),
            );
            if (!bloc.isClosed) {
              bloc.add(const PhoneVerificationPhoneEvent.codeStepClosed());
            }
          case _:
            break;
        }
      case ErrorStateStatus(:final failure):
        switch (failure) {
          // Shown under the field.
          case InvalidPhoneNumberFailure():
            break;
          case OtpLimitFailure():
            await AuthOtpLimitSheet.show(
              context,
              failure: failure,
              onRetry: _submit,
              onBack: () {},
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
    return BlocConsumer<
      PhoneVerificationPhoneBloc,
      PhoneVerificationPhoneState
    >(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final invalid = switch (state.status) {
          ErrorStateStatus(:final failure) =>
            failure is InvalidPhoneNumberFailure,
          _ => false,
        };
        return Scaffold(
          appBar: DsAppBar(
            title: l10n.phoneVerificationTitle,
            showBack: true,
            onBack: () => context.finishPhoneVerification(verified: false),
          ),
          // The button sits in the bottom bar, so a Snackbar about it floats
          // above it instead of hiding the button the person taps to retry.
          bottomNavigationBar: AuthBottomAction(
            child: DsButton(
              label: l10n.authGetCode,
              loading: state.getCodeButton.isLoading,
              onPressed: state.getCodeButton.isEnabled ? _submit : null,
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DsSpacing.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing16,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.phoneVerificationHeadline,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    l10n.phoneVerificationDescription,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  DsFormScope(
                    onSubmit: state.getCodeButton.isEnabled ? _submit : null,
                    child: DsPhoneField(
                      label: l10n.authPhoneLabel,
                      country: _country,
                      onCountryPressed: () => unawaited(_pickCountry()),
                      controller: _controller,
                      placeholder: l10n.authPhonePlaceholder,
                      errorText: invalid ? l10n.authPhoneInvalid : null,
                      onChanged: (_) => _edited(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
