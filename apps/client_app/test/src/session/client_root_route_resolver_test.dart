import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/client_root_route_resolver.dart';
import 'package:client_auth/client_auth.dart'
    show AuthWrapperRoute, RegistrationRoute;
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

List<String> _names(
  CurrentUserState state, {
  bool lastSettledWasGuest = false,
}) => [
  for (final PageRouteInfo<dynamic> route in clientRoutesForUserState(
    state.copyWith(lastSettledWasGuest: lastSettledWasGuest),
  ))
    route.routeName,
];

void main() {
  test('keeps recoverable session failures away from auth', () {
    const failure = UnknownFailure(source: 'test');

    expect(_names(const CurrentUserState()), [SplashRoute.name]);
    expect(_names(const CurrentUserState(status: StateStatus.loading())), [
      SplashRoute.name,
    ]);
    expect(_names(const CurrentUserState(status: StateStatus.error(failure))), [
      SplashRoute.name,
    ]);
  });

  test('a reload keeps the shell only after a confirmed guest', () {
    const loading = CurrentUserState(status: StateStatus.loading());
    expect(_names(loading, lastSettledWasGuest: true), [
      MainNavigationRoute.name,
    ]);
    expect(_names(loading), [SplashRoute.name]);
    expect(
      _names(
        const CurrentUserState(
          status: StateStatus.error(UnknownFailure(source: 't')),
        ),
        lastSettledWasGuest: true,
      ),
      [SplashRoute.name],
    );
  });

  test('a user saved on the device opens the shell before the load ends', () {
    for (final status in [
      const StateStatus.initial(),
      const StateStatus.loading(),
      const StateStatus.error(UnknownFailure(source: 't')),
    ]) {
      expect(_names(CurrentUserState(user: _user(), status: status)), [
        MainNavigationRoute.name,
      ]);
    }
  });

  test('opens the shell for a guest', () {
    expect(_names(const CurrentUserState(status: StateStatus.success())), [
      MainNavigationRoute.name,
    ]);
  });

  test('never holds the sign-in flow or the registration', () {
    for (final state in [
      const CurrentUserState(),
      const CurrentUserState(status: StateStatus.loading()),
      const CurrentUserState(status: StateStatus.success()),
      CurrentUserState(user: _user(), status: const StateStatus.success()),
    ]) {
      for (final settledGuest in [false, true]) {
        expect(
          _names(state, lastSettledWasGuest: settledGuest),
          isNot(
            anyOf(
              contains(AuthWrapperRoute.name),
              contains(RegistrationRoute.name),
            ),
          ),
        );
      }
    }
  });

  test('opens the main shell for an active configured user', () {
    expect(
      _names(
        CurrentUserState(user: _user(), status: const StateStatus.success()),
      ),
      [MainNavigationRoute.name],
    );
  });

  test('routes each account status to its screen', () {
    CurrentUserState with_(UserStatus status) => CurrentUserState(
      user: _user(status: status),
      status: const StateStatus.success(),
    );

    expect(_names(with_(UserStatus.active)), [MainNavigationRoute.name]);
    expect(_names(with_(UserStatus.suspended)), [AccountRestrictedRoute.name]);
    expect(_names(with_(UserStatus.banned)), [AccountRestrictedRoute.name]);
    expect(_names(with_(UserStatus.deletionRequested)), [
      AccountDeletionRoute.name,
    ]);
    expect(_names(with_(UserStatus.deleted)), [AccountDeletionRoute.name]);
  });

  test('hands the restriction details to the restricted screen', () {
    const restriction = AccountRestriction(
      status: UserStatus.banned,
      reason: 'Fraud',
    );
    final route =
        clientRoutesForUserState(
              CurrentUserState(
                user: _user(
                  status: UserStatus.banned,
                  restriction: restriction,
                ),
                status: const StateStatus.success(),
              ),
            ).single
            as AccountRestrictedRoute;

    expect(route.args?.restriction, restriction);
  });

  test('a restricted user without details gets the status only', () {
    final route =
        clientRoutesForUserState(
              CurrentUserState(
                user: _user(status: UserStatus.suspended),
                status: const StateStatus.success(),
              ),
            ).single
            as AccountRestrictedRoute;

    expect(
      route.args?.restriction,
      const AccountRestriction(status: UserStatus.suspended),
    );
  });
}

User _user({
  UserStatus status = UserStatus.active,
  AccountRestriction? restriction,
}) => User(
  id: 'user-1',
  email: 'user@example.com',
  status: status,
  isVerified: true,
  createdAt: DateTime.utc(2026),
  restriction: restriction,
);
