import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/password_credentials.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/repositories/password_auth_repository.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_password_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/verify_sms_code_use_case.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_code/auth_code_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_password/auth_password_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_phone/auth_phone_bloc.dart';
import 'package:client_auth/src/features/auth/presentation/blocs/auth_provider/auth_provider_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockPasswordAuthRepository extends Mock
    implements PasswordAuthRepository {}

class MockAccountRestrictionHolder extends Mock
    implements AccountRestrictionHolder {}

class MockAppleIdentityProvider extends Mock implements AppleIdentityProvider {}

class MockGoogleIdentityProvider extends Mock
    implements GoogleIdentityProvider {}

/// A signed-in sign-in response of the contract.
const Map<String, Object?> signedInJson = {
  'outcome': 'signed_in',
  'user_id': 'user-1',
  'tokens': {
    'access_token': 'access',
    'refresh_token': 'refresh',
    'token_type': 'bearer',
    'access_expires_at': '2026-11-27T10:15:00Z',
    'refresh_expires_at': '2026-12-27T10:00:00Z',
  },
  'consent_required': false,
  'session_scope': 'full',
  'account_restriction': null,
};

const kzPhone = PhoneNumber(
  dialCode: '+1',
  nationalNumber: '2025550143',
  nationalLength: 10,
);

/// A code sent at [sentAt]: resend after 60 s, valid 5 minutes.
SmsCodeRequest smsCodeRequest(DateTime sentAt, {String id = 'otp-1'}) =>
    SmsCodeRequest(
      otpRequestId: id,
      codeLength: 6,
      expiresAt: sentAt.add(const Duration(minutes: 5)),
      resendAvailableAt: sentAt.add(const Duration(seconds: 60)),
    );

/// What `AuthRepository.requestSmsCode` completes with.
typedef SmsCodeRequestResult = Either<Failure, SmsCodeRequest>;

/// A backend failure with [errorCode] and the envelope's context values.
BackendFailure backendFailure(
  String errorCode, {
  int statusCode = 400,
  DateTime? retryAt,
  int? attemptsLeft,
}) => BackendFailure(
  source: 'test',
  message: 'Backend message',
  details: FailureDetails(
    statusCode: statusCode,
    errorCode: errorCode,
    retryAt: retryAt,
    attemptsLeft: attemptsLeft,
  ),
);

/// The sign-in flow in English with the real blocs and use cases on a
/// mocked repository.
class AuthHarness {
  AuthHarness() {
    final requestSmsCode = RequestSmsCodeUseCase(repository);
    final verifySmsCode = VerifySmsCodeUseCase(
      repository,
      tokenHolder,
      restrictionHolder,
    );
    GetIt.instance
      ..registerFactory<AuthPhoneBloc>(() => AuthPhoneBloc(requestSmsCode))
      ..registerFactory<AuthPasswordBloc>(
        () => AuthPasswordBloc(
          SignInWithPasswordUseCase(
            passwordRepository,
            tokenHolder,
            restrictionHolder,
          ),
        ),
      )
      ..registerFactory<AuthProviderBloc>(
        () => AuthProviderBloc(
          SignInWithAppleUseCase(
            apple,
            repository,
            tokenHolder,
            restrictionHolder,
          ),
          SignInWithGoogleUseCase(
            google,
            repository,
            tokenHolder,
            restrictionHolder,
          ),
        ),
      )
      ..registerFactoryParam<AuthCodeBloc, PhoneNumber, SmsCodeRequest>(
        (phone, request) =>
            AuthCodeBloc(verifySmsCode, requestSmsCode, phone, request),
      );
    when(() => apple.isAvailable).thenReturn(const Right(false));
    when(() => google.isAvailable).thenReturn(const Right(false));
  }

  final MockAuthRepository repository = MockAuthRepository();
  final MockPasswordAuthRepository passwordRepository =
      MockPasswordAuthRepository();
  final MockAppleIdentityProvider apple = MockAppleIdentityProvider();
  final MockGoogleIdentityProvider google = MockGoogleIdentityProvider();
  final RegistrationTokenHolder tokenHolder = InMemoryRegistrationTokenHolder();
  final MockAccountRestrictionHolder restrictionHolder =
      MockAccountRestrictionHolder();
  final CoreNavigationBloc navigation = CoreNavigationBloc();

  /// The auth paths the flow pushed, as the app router receives them.
  final List<String> openedPaths = [];
  late AuthTestRouter router;

  static void setUpAll() {
    registerFallbackValue(kzPhone);
    registerFallbackValue(
      const PasswordCredentials(username: 'user', password: 'pass'),
    );
    registerFallbackValue(
      const AccountRestriction(status: UserStatus.suspended),
    );
    registerFallbackValue(
      const AppleCredential(identityToken: 'apple-token', nonce: 'nonce'),
    );
    registerFallbackValue(
      const VerifySmsCodeParams(otpRequestId: 'otp', code: '000000'),
    );
  }

  Future<void> dispose() async {
    await navigation.close();
    await GetIt.instance.reset();
  }

  /// Pumps the flow with [routes] as the auth flow's stack.
  Future<void> pump(
    WidgetTester tester, {
    List<PageRouteInfo<dynamic>> routes = const [AuthPhoneRoute()],
  }) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The hero animation loops forever; reduced motion lets it settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    router = AuthTestRouter(openedPaths);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: navigation,
        child: MaterialApp.router(
          routerConfig: router.config(
            deepLinkBuilder: (_) =>
                DeepLink([AuthWrapperRoute(children: routes)]),
          ),
          theme: DsTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
            ClientAuthLocalizations.delegate,
          ],
          supportedLocales: ClientAuthLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// The sign-in flow of `clientAuthFlowRoutes` as the root of a test app.
class AuthTestRouter extends RootStackRouter {
  AuthTestRouter(this.openedPaths);

  final List<String> openedPaths;

  @override
  List<AutoRoute> get routes => [
    ...gateRoutes(openedPaths),
    AutoRoute(
      page: AuthWrapperRoute.page,
      path: '/',
      initial: true,
      children: [
        AutoRoute(page: AuthPhoneRoute.page, path: 'phone', initial: true),
        AutoRoute(page: AuthCodeRoute.page, path: 'code'),
        AutoRoute(page: AuthPasswordRoute.page, path: 'password'),
      ],
    ),
  ];
}

/// The auth paths of `ClientAuthPaths` as the module tests receive them: the
/// path is recorded in [opened] and the navigation is blocked, so the screen
/// under test stays on top (the real app opens them as routes).
List<AutoRoute> gateRoutes(List<String> opened) => [
  for (final path in [
    ClientAuthPaths.signIn,
    ClientAuthPaths.signUp,
    ClientProfilePaths.deletionNotice,
  ])
    AutoRoute(
      page: PageInfo.emptyShell('Gate$path'),
      path: path,
      guards: [
        AutoRouteGuard.simple((resolver, router) {
          final query = resolver.route.queryParams.rawMap;
          opened.add(
            Uri(
              path: path,
              queryParameters: query.isEmpty
                  ? null
                  : {for (final e in query.entries) e.key: '${e.value}'},
            ).toString(),
          );
          resolver.next(false);
        }),
      ],
    ),
];
