// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_auth_router.dart';

/// generated route for
/// [AuthWrapperScreen]
class AuthWrapperRoute extends PageRouteInfo<void> {
  const AuthWrapperRoute({List<PageRouteInfo>? children})
    : super(AuthWrapperRoute.name, initialChildren: children);

  static const String name = 'AuthWrapperRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthWrapperScreen();
    },
  );
}

/// generated route for
/// [BrowserSignInScreen]
class BrowserSignInRoute extends PageRouteInfo<BrowserSignInRouteArgs> {
  BrowserSignInRoute({String? mode, Key? key, List<PageRouteInfo>? children})
    : super(
        BrowserSignInRoute.name,
        args: BrowserSignInRouteArgs(mode: mode, key: key),
        rawQueryParams: {'mode': mode},
        initialChildren: children,
      );

  static const String name = 'BrowserSignInRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<BrowserSignInRouteArgs>(
        orElse: () =>
            BrowserSignInRouteArgs(mode: queryParams.optString('mode')),
      );
      return WrappedRoute(
        child: BrowserSignInScreen(mode: args.mode, key: args.key),
      );
    },
  );
}

class BrowserSignInRouteArgs {
  const BrowserSignInRouteArgs({this.mode, this.key});

  final String? mode;

  final Key? key;

  @override
  String toString() {
    return 'BrowserSignInRouteArgs{mode: $mode, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BrowserSignInRouteArgs) return false;
    return mode == other.mode && key == other.key;
  }

  @override
  int get hashCode => mode.hashCode ^ key.hashCode;
}

/// generated route for
/// [ChangeEmailScreen]
class ChangeEmailRoute extends PageRouteInfo<void> {
  const ChangeEmailRoute({List<PageRouteInfo>? children})
    : super(ChangeEmailRoute.name, initialChildren: children);

  static const String name = 'ChangeEmailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ChangeEmailScreen());
    },
  );
}

/// generated route for
/// [ChangePasswordScreen]
class ChangePasswordRoute extends PageRouteInfo<void> {
  const ChangePasswordRoute({List<PageRouteInfo>? children})
    : super(ChangePasswordRoute.name, initialChildren: children);

  static const String name = 'ChangePasswordRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ChangePasswordScreen());
    },
  );
}
