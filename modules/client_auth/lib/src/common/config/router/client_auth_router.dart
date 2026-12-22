import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/constants/client_auth_navigation_paths.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/screens/change_email_screen.dart';
import 'package:client_auth/src/features/change_sign_in_detail/presentation/screens/change_password_screen.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/screens/auth_wrapper_screen.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/screens/browser_sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

part 'client_auth_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAuthRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientAuthFlowRoutes,
    ...clientAuthAccountRoutes,
  ];
}

/// The sign-in flow as a route of the app's root router, at
/// `ClientAuthPaths.signIn`. It opens above whatever the person sees: the
/// shell, a tab or a page pushed over it. People sign in or register on the
/// provider's page in the browser.
///
/// The flow slides up and leaves at once, with no exit animation: a route
/// that is still leaving takes the pageless routes above it along (the
/// "Continue with joining?" prompt a pending action opens right after the
/// sign-in).
final List<AutoRoute> clientAuthFlowRoutes = [
  CustomRoute<void>(
    page: AuthWrapperRoute.page,
    path: ClientAuthPaths.signIn,
    transitionsBuilder: TransitionsBuilders.slideBottom,
    reverseDuration: Duration.zero,
    children: [
      AutoRoute(
        page: BrowserSignInRoute.page,
        path: ClientAuthNavigationPaths.browser,
        initial: true,
      ),
    ],
  ),
];

/// Over the whole app, opened by path (`ClientAuthPaths`): what a signed-in
/// person changes on the provider's page in the browser.
final List<AutoRoute> clientAuthAccountRoutes = [
  AutoRoute(
    page: ChangePasswordRoute.page,
    path: ClientAuthPaths.changePassword,
  ),
  AutoRoute(
    page: ChangeEmailRoute.page,
    path: ClientAuthPaths.changeEmail,
  ),
];
