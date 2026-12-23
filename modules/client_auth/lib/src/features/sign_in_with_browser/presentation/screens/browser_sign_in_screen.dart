import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/browser_sign_in_failure_text_x.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/blocs/browser_sign_in/browser_sign_in_bloc.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/widgets/auth_hero_animation.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/widgets/browser_sign_in_button.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Sign-in through the provider's page in the system browser: sign in or
/// create an account. The password is typed on that page, never in the app.
/// Closing the browser leaves this screen as it was.
@RoutePage()
class BrowserSignInScreen extends StatelessWidget
    with UiFailureHandlerMixin
    implements AutoRouteWrapper {
  const BrowserSignInScreen({@queryParam this.mode, super.key});

  /// The `name` of a `SignInMode`: what the person asked for, whose button
  /// comes first.
  final String? mode;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<BrowserSignInBloc>(),
    child: this,
  );

  void _onStatusChanged(BuildContext context, BrowserSignInState state) {
    switch (state.status) {
      case SuccessStateStatus():
        context.read<NavigationBloc>().add(
          const NavigationEvent.authenticated(),
        );
      case ErrorStateStatus(:final failure):
        unawaited(
          handleFailure(
            failure,
            context,
            message: failure.browserSignInMessage(context),
          ),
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
    final register = mode == SignInMode.register.name;
    final modes = register
        ? const [SignInMode.register, SignInMode.signIn]
        : const [SignInMode.signIn, SignInMode.register];
    // The flow opens over the signed-out shell: closing it pops it from the
    // root router.
    final flowRouter = context.router.parent<StackRouter>();
    final close = flowRouter != null && flowRouter.canPop()
        ? () => unawaited(flowRouter.maybePop())
        : null;
    return BlocConsumer<BrowserSignInBloc, BrowserSignInState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStatusChanged,
      builder: (context, state) => Scaffold(
        appBar: DsAppBar(
          title: register ? l10n.authBrowserRegister : l10n.authTitle,
          showBack: close != null,
          onBack: close,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.spacing16),
            child: DsContentWidth.form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing16,
                children: [
                  const AuthHeroAnimation(),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.authBrowserHeadline,
                      style: text.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    l10n.authBrowserDescription,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  for (final (index, mode) in modes.indexed)
                    BrowserSignInButton(
                      mode: mode,
                      primary: index == 0,
                      status: mode == SignInMode.register
                          ? state.registerButton
                          : state.signInButton,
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
        ),
      ),
    );
  }
}
