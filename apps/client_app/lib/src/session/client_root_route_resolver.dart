import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The declarative root stack for [state]. It depends on the user state
/// alone and never holds the sign-in flow or the registration: those are
/// routes of the root router above it (`ClientAuthPaths.signIn`, `signUp`).
///
/// A guest (a confirmed empty session) lands on the main shell (BRQ-01
/// R18, S11, AC21). A failed session without a user keeps the splash, and so
/// does a loading one, unless the last settled state was a confirmed guest
/// ([lastSettledWasGuest]): then the shell stays, with its selected tab,
/// while the session reloads (after a sign-in, for example).
///
/// A suspended or banned user sees the restricted state, a user with a
/// deletion request or a deleted one the deletion state (BRQ-01 A19, Story
/// 101.6). A guest who meets a pending deletion sees the notice, a route of
/// the root router (`ClientProfilePaths.deletionNotice`), not part of this
/// stack.
List<PageRouteInfo<dynamic>> clientRoutesForUserState(
  UserState state, {
  bool lastSettledWasGuest = false,
}) {
  final user = state.user;
  if (user != null) {
    return [
      switch (user.status) {
        UserStatus.suspended || UserStatus.banned => AccountRestrictedRoute(
          restriction:
              user.restriction ?? AccountRestriction(status: user.status),
        ),
        UserStatus.deletionRequested => AccountDeletionRoute(),
        UserStatus.deleted => AccountDeletionRoute(isDeleted: true),
        UserStatus.active => const MainNavigationRoute(),
      },
    ];
  }

  if (state.status.isLoading && lastSettledWasGuest) {
    return const [MainNavigationRoute()];
  }

  if (state.status.isInitial ||
      state.status.isLoading ||
      state.status.isError) {
    return const [SplashRoute()];
  }

  return const [MainNavigationRoute()];
}
