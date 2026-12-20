import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/account_status/presentation/blocs/support_contact/support_contact_bloc.dart';
import 'package:client_profile/src/features/account_status/presentation/illustrations/account_status_illustration.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen state of a blocked or restricted account: a neutral
/// message, when a restriction ends if it does, and only what a restricted
/// session may do: contact support (when the app has a contact), check again
/// and sign out. No Back, no navigation.
@RoutePage()
class AccountRestrictedScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AccountRestrictedScreen({required this.restriction, super.key});

  final AccountRestriction restriction;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SupportContactBloc>()
          ..add(const SupportContactEvent.started()),
    child: this,
  );

  void _signOut(BuildContext context) => context.read<CoreNavigationBloc>().add(
    const CoreNavigationEvent.loggedOut(),
  );

  /// The restriction may have ended or been lifted: ask for the status again.
  void _checkAgain(BuildContext context) =>
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.refreshUser(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final banned = restriction.status == UserStatus.banned;
    final blockedUntil = restriction.blockedUntil;
    // An end date in the past says nothing: show no date.
    final ended = blockedUntil != null && blockedUntil.isBefore(DateTime.now());
    return BlocListener<SupportContactBloc, SupportContactState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.status.isError,
      listener: (context, state) => DsSnackbar.show(
        context,
        message: l10n.accountRestrictedContactFailed,
        tone: DsSnackbarTone.error,
      ),
      child: PopScope(
        canPop: false,
        child: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: DsAnswerPage(
                  status: DsAnswerPageStatus.error,
                  illustration: AccountStatusIllustration.blocked,
                  title: banned
                      ? l10n.accountRestrictedBannedTitle
                      : l10n.accountRestrictedSuspendedTitle,
                  description: l10n.accountRestrictedMessage,
                  details: !banned && blockedUntil != null && !ended
                      ? l10n.accountRestrictedUntil(blockedUntil.toLocal())
                      : null,
                  primaryActionLabel: l10n.accountRestrictedSignOut,
                  onPrimaryAction: () => _signOut(context),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: DsSpacing.spacing8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _ContactSupportButton(),
                      DsButton(
                        label: l10n.accountRestrictedCheckAgain,
                        type: DsButtonType.text,
                        onPressed: () => _checkAgain(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactSupportButton extends StatelessWidget {
  const _ContactSupportButton();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SupportContactBloc, SupportContactState>(
        builder: (context, state) {
          if (state.contact == null) return const SizedBox.shrink();
          final status = state.contactButton;
          return DsButton(
            label: context.l10n.accountRestrictedContactSupport,
            type: DsButtonType.text,
            loading: status.isLoading,
            onPressed: status.isEnabled
                ? () => context.read<SupportContactBloc>().add(
                    const SupportContactEvent.contactPressed(),
                  )
                : null,
          );
        },
      );
}
