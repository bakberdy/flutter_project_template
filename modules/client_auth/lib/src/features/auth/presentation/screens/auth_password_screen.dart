import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_password/auth_password_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/auth_failure_text_x.dart';
import 'package:client_auth/src/features/auth/presentation/extensions/sign_in_outcome_navigation_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in with a username and a password. A wrong pair is shown under the
/// password field; any other failure is a Snackbar and the form stays. A
/// completed sign-in is routed like the SMS one.
@RoutePage()
class AuthPasswordScreen extends StatefulWidget implements AutoRouteWrapper {
  const AuthPasswordScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<AuthPasswordBloc>(),
    child: this,
  );

  @override
  State<AuthPasswordScreen> createState() => _AuthPasswordScreenState();
}

class _AuthPasswordScreenState extends State<AuthPasswordScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<AuthPasswordBloc>().add(
    AuthPasswordEvent.submitted(
      PasswordCredentials(
        username: _username.text,
        password: _password.text,
      ),
    ),
  );

  void _edited() =>
      context.read<AuthPasswordBloc>().add(const AuthPasswordEvent.edited());

  void _onStateChanged(BuildContext context, AuthPasswordState state) {
    switch (state.status) {
      case SuccessStateStatus():
        if (state.outcome case final outcome?) {
          context.routeSignInOutcome(outcome);
        }
      case ErrorStateStatus(:final failure):
        // Shown under the password field.
        if (failure is InvalidCredentialsFailure) return;
        if (context.openDeletionPending(failure)) return;
        DsSnackbar.show(
          context,
          message: failure.authMessage(context),
          tone: DsSnackbarTone.error,
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    return BlocConsumer<AuthPasswordBloc, AuthPasswordState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder: (context, state) {
        final invalid = switch (state.status) {
          ErrorStateStatus(:final failure) =>
            failure is InvalidCredentialsFailure,
          _ => false,
        };
        final busy = state.status.isLoading || state.status.isSuccess;
        return Scaffold(
          appBar: DsAppBar(title: l10n.authPasswordTitle),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DsSpacing.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing16,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.authPasswordHeadline,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    l10n.authPasswordDescription,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  DsFormScope(
                    onSubmit: busy ? null : _submit,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpacing.spacing16,
                      children: [
                        DsTextField(
                          label: l10n.authPasswordUsernameLabel,
                          controller: _username,
                          keyboardType: TextInputType.text,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.username],
                          onChanged: (_) => _edited(),
                        ),
                        DsPasswordField(
                          label: l10n.authPasswordLabel,
                          controller: _password,
                          errorText: invalid ? l10n.authPasswordInvalid : null,
                          onChanged: (_) => _edited(),
                        ),
                      ],
                    ),
                  ),
                  DsButton(
                    label: l10n.authPasswordSubmit,
                    loading: state.status.isLoading,
                    onPressed: busy ? null : _submit,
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
