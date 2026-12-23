import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/change_password/presentation/blocs/change_password/change_password_bloc.dart';
import 'package:client_auth/src/features/change_password/presentation/extensions/change_password_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Change password": what happens in the browser, the address of the account
/// to sign in with there, and the button that opens it. The old and the new
/// password are typed on the provider's page, never in the app.
///
/// The browser never opens by itself: a link that leads here changes nothing.
/// The page closes once the password is changed.
@RoutePage()
class ChangePasswordScreen extends StatefulWidget implements AutoRouteWrapper {
  const ChangePasswordScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<ChangePasswordBloc>(),
    child: this,
  );

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen>
    with UiFailureHandlerMixin {
  @override
  void initState() {
    super.initState();
    // The page names the account to sign in with, and staff may have changed
    // its address since the user was loaded.
    context.read<NavigationBloc>().add(
      const NavigationEvent.userRefreshRequested(),
    );
  }

  /// The browser is closed again.
  void _onReturned(BuildContext context, ChangePasswordState state) {
    final status = state.status;
    if (status is ErrorStateStatus) {
      unawaited(
        handleFailure(
          status.failure,
          context,
          message: status.failure.changePasswordMessage(context),
        ),
      );
    }
    if (!status.isSuccess) return;
    DsSnackbar.show(
      context,
      message: context.l10n.authChangePasswordDone,
      tone: DsSnackbarTone.success,
    );
    // The session may have ended while the browser was open: its prompt lies
    // above this page then, and stays.
    if (ModalRoute.of(context)?.isCurrent ?? false) context.router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final address = context.select<UserBloc, String?>(
      (bloc) => bloc.state.user?.email,
    );
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (previous, current) =>
          previous.status.isLoading && !current.status.isLoading,
      listener: _onReturned,
      builder: (context, state) => Scaffold(
        appBar: DsAppBar(title: l10n.authChangePasswordTitle),
        bottomNavigationBar: DsBottomActionBar(
          primary: DsBottomAction(
            label: l10n.authChangeContinue,
            loading: state.continueButton.isLoading,
            onPressed: state.continueButton.isEnabled
                ? () => context.read<ChangePasswordBloc>().add(
                    ChangePasswordEvent.requested(
                      userId: context.read<UserBloc>().state.user?.id,
                    ),
                  )
                : null,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.spacing16),
            child: DsContentWidth.form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing16,
                children: [
                  Text(
                    l10n.authChangePasswordDescription,
                    style: context.dsText.bodyLarge?.copyWith(
                      color: context.dsColors.onSurface,
                    ),
                  ),
                  if (address != null && address.isNotEmpty)
                    DsListGroup(
                      header: l10n.authChangePasswordAccount,
                      children: [
                        DsSettingsRow(
                          title: address,
                          accessory: DsSettingsAccessory.none,
                        ),
                      ],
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
