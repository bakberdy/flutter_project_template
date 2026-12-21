import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/repositories/phone_verification_repository.dart';
import 'package:client_auth/src/common/domain/usecases/watch_countdown_use_case.dart';
import 'package:client_auth/src/common/presentation/blocs/countdown/countdown_bloc.dart';
import 'package:client_auth/src/features/account_link/domain/usecases/confirm_account_link_use_case.dart';
import 'package:client_auth/src/features/account_link/presentation/blocs/phone_verification_link/phone_verification_link_bloc.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import 'auth_harness.dart';

class MockPhoneVerificationRepository extends Mock
    implements PhoneVerificationRepository {}

/// An unverified Apple / Google account.
final unverifiedUser = User(
  id: 'user-b',
  email: '',
  status: UserStatus.active,
  isVerified: false,
  createdAt: DateTime.utc(2026, 11),
);

/// The phone verification as the client app runs it: a host screen asks
/// the real [ClientPhoneVerificationGate], whose contract pushes the flow
/// on the root router, with the real blocs and use cases on a mocked
/// repository.
class PhoneVerificationHarness {
  PhoneVerificationHarness() {
    final requestCode = RequestPhoneVerificationCodeUseCase(repository);
    GetIt.instance
      ..registerFactoryParam<CountdownBloc, DateTime, void>(
        (until, _) => CountdownBloc(const WatchCountdownUseCase(), until),
      )
      ..registerFactory<PhoneVerificationPhoneBloc>(
        () => PhoneVerificationPhoneBloc(requestCode),
      )
      ..registerFactoryParam<
        PhoneVerificationCodeBloc,
        PhoneNumber,
        SmsCodeRequest
      >(
        (phone, request) => PhoneVerificationCodeBloc(
          VerifyPhoneUseCase(repository),
          ResendPhoneVerificationCodeUseCase(requestCode),
          phone,
          request,
        ),
      )
      ..registerFactoryParam<
        PhoneVerificationLinkBloc,
        PhoneLinkRequired,
        void
      >(
        (link, _) => PhoneVerificationLinkBloc(
          ConfirmAccountLinkUseCase(repository),
          link,
        ),
      );
    gate = ClientPhoneVerificationGate(
      currentUser: () async => user,
      openPath: (path) {
        openedPaths.add(path);
        return router.push<bool>(const PhoneVerificationWrapperRoute());
      },
    );
  }

  final MockPhoneVerificationRepository repository =
      MockPhoneVerificationRepository();
  final RecordingNavigationController navigation =
      RecordingNavigationController();
  final List<String> openedPaths = [];
  late final ClientPhoneVerificationGate gate;
  late PhoneVerificationTestRouter router;
  User? user = unverifiedUser;

  static void setUpAll() {
    AuthHarness.setUpAll();
    registerFallbackValue(
      const VerifySmsCodeParams(otpRequestId: 'otp', code: '000000'),
    );
  }

  Future<void> dispose() async {
    await navigation.dispose();
    await GetIt.instance.reset();
  }

  /// Pumps the host screen.
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = PhoneVerificationTestRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider<NavigationController>.value(
        value: navigation,
        child: MaterialApp.router(
          routerConfig: router.config(),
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

  /// Asks the gate, as a join or publish flow would, and lets the flow
  /// open; the result arrives once the flow closes.
  Future<bool> ensureVerified(WidgetTester tester) async {
    final result = gate.ensureVerified();
    await tester.pumpAndSettle();
    return result;
  }
}

/// Stands for the app under the phone verification.
class PhoneVerificationHostPage extends StatelessWidget {
  const PhoneVerificationHostPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('Host'));
}

class PhoneVerificationHostRoute extends PageRouteInfo<void> {
  const PhoneVerificationHostRoute() : super(name);

  static const name = 'PhoneVerificationHostRoute';

  static final PageInfo page = PageInfo(
    name,
    builder: (_) => const PhoneVerificationHostPage(),
  );
}

/// `clientAuthPhoneVerificationRoutes` on a root router over a host page.
class PhoneVerificationTestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: PhoneVerificationHostRoute.page, path: '/', initial: true),
    ...clientAuthPhoneVerificationRoutes,
  ];
}
