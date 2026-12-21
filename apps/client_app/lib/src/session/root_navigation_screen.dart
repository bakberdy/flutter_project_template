import 'package:auto_route/auto_route.dart';
import 'package:client_app/app/localization/client_app_localization_x.dart';
import 'package:client_app/src/session/client_root_route_resolver.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The declarative root stack: the session decides the screen. It never holds
/// the sign-in flow or the registration; those are routes of the root router
/// above it. A user appearing closes a deletion notice that is still open.
@RoutePage()
class RootNavigationScreen extends StatelessWidget {
  const RootNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<CurrentUserBloc, CurrentUserState>(
        listenWhen: (previous, current) =>
            previous.user == null && current.user != null,
        // A user who signed in leaves the deletion notice behind.
        listener: (context, state) => context.router.root.removeWhere(
          (route) => route.name == DeletionNoticeRoute.name,
        ),
        child: BlocBuilder<CurrentUserBloc, CurrentUserState>(
          builder: (context, state) {
            final failure = state.lastFailure;
            return Stack(
              children: [
                Positioned.fill(
                  child: KeyedSubtree(
                    key: ValueKey(state.accountChanges),
                    child: AutoRouter.declarative(
                      routes: (_) => clientRoutesForUserState(state),
                    ),
                  ),
                ),
                if (state.user == null &&
                    failure != null &&
                    (state.status.isError || state.status.isLoading))
                  Positioned.fill(
                    child: _SessionLoadFailure(
                      failure: failure,
                      retrying: state.status.isLoading,
                    ),
                  ),
              ],
            );
          },
        ),
      );
}

/// The session failed to load and there is no user: the error with Retry.
/// A retry keeps the error on screen with its button loading until the
/// session loads or fails again; a first load shows nothing here (the
/// splash beneath).
class _SessionLoadFailure extends StatelessWidget {
  const _SessionLoadFailure({required this.failure, required this.retrying});

  final Failure failure;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    return DsAnswerPage(
      status: failure is NoConnectionFailure
          ? DsAnswerPageStatus.offline
          : DsAnswerPageStatus.error,
      illustration: failure is NoConnectionFailure
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: context.l10n.sessionLoadFailureTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: context.l10n.retry,
      primaryActionLoading: retrying,
      onPrimaryAction: () => context.read<CurrentUserBloc>().add(
        const CurrentUserEvent.refreshRequested(),
      ),
    );
  }
}
