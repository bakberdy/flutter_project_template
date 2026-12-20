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
class RootNavigationScreen extends StatefulWidget {
  const RootNavigationScreen({super.key});

  @override
  State<RootNavigationScreen> createState() => _RootNavigationScreenState();
}

class _RootNavigationScreenState extends State<RootNavigationScreen> {
  /// Whether the last settled session state was a confirmed guest. A reload
  /// then keeps the shell; a first load or a retry after an error does not.
  bool _lastSettledWasGuest = false;

  /// The id of the user the stack last showed.
  String? _userId;

  /// Changes when one user id is replaced by another directly, so nothing of
  /// the previous account stays mounted.
  int _accountChanges = 0;

  /// Folds [state] into the history the stack depends on. It only follows the
  /// states in order, so building twice for one state changes nothing.
  void _track(CurrentUserState state) {
    final user = state.user;
    if (user != null) {
      if (_userId != null && _userId != user.id) _accountChanges++;
      _userId = user.id;
      _lastSettledWasGuest = false;
      return;
    }
    _userId = null;
    switch (state.status) {
      case SuccessStateStatus():
        _lastSettledWasGuest = true;
      case ErrorStateStatus():
        _lastSettledWasGuest = false;
      case InitialStateStatus() || LoadingStateStatus():
        break;
    }
  }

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
            _track(state);
            return Stack(
              children: [
                Positioned.fill(
                  child: KeyedSubtree(
                    key: ValueKey(_accountChanges),
                    child: AutoRouter.declarative(
                      routes: (_) => clientRoutesForUserState(
                        state,
                        lastSettledWasGuest: _lastSettledWasGuest,
                      ),
                    ),
                  ),
                ),
                if (state.user == null &&
                    (state.status.isError || state.status.isLoading))
                  Positioned.fill(child: _SessionLoadFailure(state: state)),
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
class _SessionLoadFailure extends StatefulWidget {
  const _SessionLoadFailure({required this.state});

  final CurrentUserState state;

  @override
  State<_SessionLoadFailure> createState() => _SessionLoadFailureState();
}

class _SessionLoadFailureState extends State<_SessionLoadFailure> {
  /// The last failure, kept while its retry runs.
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_SessionLoadFailure oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    switch (widget.state.status) {
      case ErrorStateStatus(:final failure):
        _failure = failure;
      case LoadingStateStatus():
        break;
      case InitialStateStatus() || SuccessStateStatus():
        _failure = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final failure = _failure;
    if (failure == null) return const SizedBox.shrink();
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
      primaryActionLoading: widget.state.status.isLoading,
      onPrimaryAction: () => context.read<CurrentUserBloc>().add(
        const CurrentUserEvent.refreshRequested(),
      ),
    );
  }
}
