import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/common/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/extensions/sign_in_outcome_navigation_x.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_country_picker.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:client_auth/src/features/sign_in/presentation/widgets/auth_hero_animation.dart';
import 'package:client_auth/src/features/sign_in_with_provider/presentation/sign_in_with_provider_presentation.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in, step 1: the phone number, with the default country preselected, or
/// "Continue with Apple / Google": a provider sign-in is routed like the SMS
/// one; a cancel or failure stays here with a Snackbar. The legal documents
/// open from here without signing in
@RoutePage()
class AuthPhoneScreen extends StatefulWidget implements AutoRouteWrapper {
  const AuthPhoneScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SignInBloc>()..add(const SignInEvent.started()),
    child: this,
  );

  @override
  State<AuthPhoneScreen> createState() => _AuthPhoneScreenState();
}

class _AuthPhoneScreenState extends State<AuthPhoneScreen> {
  /// Keeps "Get code", right under the field, above the open keyboard: the
  /// supporting text of the field, the gaps and the button.
  static const _getCodeVisible = EdgeInsets.only(
    top: DsSpacing.spacing20,
    bottom: DsSpacing.spacing64 + DsSize.buttonMedium,
  );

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

  void _submit() =>
      context.read<SignInBloc>().add(SignInEvent.codeRequested(_phone));

  void _edited() =>
      context.read<SignInBloc>().add(const SignInEvent.phoneEdited());

  Future<void> _pickCountry() async {
    final picked = await pickAuthCountry(context, selected: _country);
    if (picked == null || picked == _country || !mounted) return;
    setState(() => _country = picked);
    _edited();
  }

  void _onProviderChanged(BuildContext context, SignInState state) {
    switch (state.providerStatus) {
      case SuccessStateStatus():
        if (state.outcome case final outcome?) {
          context.routeSignInOutcome(outcome);
          // A new identity moves on to the registration; coming back, the
          // buttons must work again.
          if (outcome is RegistrationRequired) {
            context.read<SignInBloc>().add(const SignInEvent.followUpClosed());
          }
        }
      case ErrorStateStatus(:final failure):
        if (context.openDeletionPending(failure)) return;
        DsSnackbar.show(
          context,
          message: failure.authMessage(context),
          // Closing the provider's sheet is not an error.
          tone: failure is ProviderSignInCancelledFailure
              ? DsSnackbarTone.neutral
              : DsSnackbarTone.error,
        );
      default:
        break;
    }
  }

  Future<void> _onStateChanged(
    BuildContext context,
    SignInState state,
  ) async {
    switch (state.codeStatus) {
      case SuccessStateStatus():
        final phone = state.phone;
        final request = state.request;
        if (phone != null && request != null) {
          final bloc = context.read<SignInBloc>();
          await context.router.push(
            AuthCodeRoute(phone: phone, request: request),
          );
          if (!bloc.isClosed) bloc.add(const SignInEvent.codeStepClosed());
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
              // The number is on this screen already.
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
    // The flow opens over the signed-out shell: closing its
    // first screen pops the whole flow from the root router.
    final flowRouter = context.router.parent<StackRouter>();
    final close = flowRouter != null && flowRouter.canPop()
        ? () => unawaited(flowRouter.maybePop())
        : null;
    return BlocListener<SignInBloc, SignInState>(
      listenWhen: (previous, current) =>
          previous.providerStatus != current.providerStatus,
      listener: _onProviderChanged,
      child: BlocConsumer<SignInBloc, SignInState>(
        listenWhen: (previous, current) =>
            previous.codeStatus != current.codeStatus,
        listener: _onStateChanged,
        builder: (context, state) {
          final invalid = switch (state.codeStatus) {
            ErrorStateStatus(:final failure) =>
              failure is InvalidPhoneNumberFailure,
            _ => false,
          };
          return Scaffold(
            appBar: DsAppBar(
              title: l10n.authTitle,
              showBack: close != null,
              onBack: close,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DsSpacing.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: DsSpacing.spacing16,
                  children: [
                    const AuthHeroAnimation(),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.authPhoneHeadline,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      l10n.authPhoneDescription,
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
                        scrollPadding: _getCodeVisible,
                      ),
                    ),
                    DsButton(
                      label: l10n.authGetCode,
                      loading: state.getCodeButton.isLoading,
                      onPressed: state.getCodeButton.isEnabled ? _submit : null,
                    ),
                    AuthProviderButtons(
                      buttons: state.providerButtons,
                      onPressed: (provider) => context.read<SignInBloc>().add(
                        SignInEvent.providerRequested(provider),
                      ),
                    ),
                    Center(
                      child: DsLink(
                        label: l10n.authDocuments,
                        onPressed: () => unawaited(
                          context.router.pushPath(
                            ClientPreferencesPaths.legalDocuments,
                          ),
                        ),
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
