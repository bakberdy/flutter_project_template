import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/constants/client_auth_navigation_paths.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/account_link/presentation/screens/phone_verification_link_screen.dart';
import 'package:client_auth/src/features/phone_verification/presentation/screens/phone_verification_code_screen.dart';
import 'package:client_auth/src/features/phone_verification/presentation/screens/phone_verification_phone_screen.dart';
import 'package:client_auth/src/features/phone_verification/presentation/screens/phone_verification_wrapper_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_consents_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_profile_screen.dart';
import 'package:client_auth/src/features/registration/presentation/screens/registration_screen.dart';
import 'package:client_auth/src/features/sign_in/presentation/screens/auth_phone_screen.dart';
import 'package:client_auth/src/features/sign_in/presentation/screens/auth_wrapper_screen.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/screens/browser_sign_in_screen.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/screens/auth_code_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

part 'client_auth_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class ClientAuthRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    ...clientAuthFlowRoutes,
    ...clientAuthPhoneVerificationRoutes,
  ];
}

/// The registration steps under `RegistrationRoute`.
final List<AutoRoute> registrationRoutes = [
  AutoRoute(
    page: RegistrationConsentsRoute.page,
    path: ClientAuthNavigationPaths.registrationConsents,
    initial: true,
  ),
  AutoRoute(
    page: RegistrationProfileRoute.page,
    path: ClientAuthNavigationPaths.registrationProfile,
  ),
];

/// The steps of the sign-in flow under `AuthWrapperRoute`.
final List<AutoRoute> _signInSteps = [
  AutoRoute(
    page: AuthPhoneRoute.page,
    path: ClientAuthNavigationPaths.phone,
    initial: true,
  ),
  AutoRoute(page: AuthCodeRoute.page, path: ClientAuthNavigationPaths.code),
];

/// The sign-in flow and the registration as routes of the app's root router,
/// at `ClientAuthPaths.signIn` and `ClientAuthPaths.signUp`. They open above
/// whatever the person sees: the shell, a tab or a page pushed over it. Their
/// steps (`phone`, `code`, `consents`, ...) are children that the flow opens
/// itself; the app's route guard refuses a step opened by path.
///
/// Each flow slides up and leaves at once, with no exit animation: a route
/// that is still leaving takes the pageless routes above it along (the
/// "Continue with joining?" prompt a pending action opens right after the
/// sign-in).
final List<AutoRoute> clientAuthFlowRoutes = [
  CustomRoute<void>(
    page: AuthWrapperRoute.page,
    path: ClientAuthPaths.signIn,
    transitionsBuilder: TransitionsBuilders.slideBottom,
    reverseDuration: Duration.zero,
    children: _signInSteps,
  ),
  CustomRoute<void>(
    page: RegistrationRoute.page,
    path: ClientAuthPaths.signUp,
    transitionsBuilder: TransitionsBuilders.slideBottom,
    reverseDuration: Duration.zero,
    children: registrationRoutes,
  ),
];

/// The sign-in through the provider's page in the browser, for an app that
/// signs people in through Keycloak. It takes the place of
/// [clientAuthFlowRoutes] and [clientAuthPhoneVerificationRoutes]: people
/// register on that page, so there is no `ClientAuthPaths.signUp`.
final List<AutoRoute> clientAuthBrowserFlowRoutes = [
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

/// The phone verification: the client app
/// places it on its root router, above the whole shell, and pushes it by
/// `ClientAuthPaths.phoneVerification` for the `PhoneVerificationGate`; it
/// pops with true once verified.
final List<AutoRoute> clientAuthPhoneVerificationRoutes = [
  AutoRoute(
    page: PhoneVerificationWrapperRoute.page,
    path: ClientAuthPaths.phoneVerification,
    children: [
      AutoRoute(
        page: PhoneVerificationPhoneRoute.page,
        path: ClientAuthNavigationPaths.phone,
        initial: true,
      ),
      AutoRoute(
        page: PhoneVerificationCodeRoute.page,
        path: ClientAuthNavigationPaths.code,
      ),
      AutoRoute(
        page: PhoneVerificationLinkRoute.page,
        path: ClientAuthNavigationPaths.phoneVerificationLink,
      ),
    ],
  ),
];
