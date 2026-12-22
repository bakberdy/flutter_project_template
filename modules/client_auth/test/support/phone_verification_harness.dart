import 'dart:async';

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
import 'package:client_auth/src/features/phone_verification/domain/usecases/check_phone_verified_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_phone/phone_verification_phone_bloc.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_requirement/phone_verification_requirement_bloc.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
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

/// The phone verification as the client app runs it: a host screen with the
/// real [RequirePhoneVerification] opens the flow by path on the root router,
/// with the real blocs and use cases on a mocked repository.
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
          ResendPhoneVerificationCodeUseCase(repository),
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
    GetIt.instance.registerFactory<PhoneVerificationRequirementBloc>(
      () => PhoneVerificationRequirementBloc(
        CheckPhoneVerifiedUseCase(_users),
        _refreshUser,
      ),
    );
  }

  final MockPhoneVerificationRepository repository =
      MockPhoneVerificationRepository();
  final RecordingNavigationBloc navigation = RecordingNavigationBloc();
  late PhoneVerificationTestRouter router;
  late final _users = _HeldUsers(this);
  final _refreshUser = _MockRefreshUser();
  Completer<bool>? _pending;
  VoidCallback? _verify;

  /// The signed-in user the check reads; null for a guest.
  User? user = unverifiedUser;

  /// Loads of the user after a verified phone.
  RefreshCurrentUserUseCase get refreshUser => _refreshUser;

  static void setUpAll() {
    AuthHarness.setUpAll();
    registerFallbackValue(
      const VerifySmsCodeParams(otpRequestId: 'otp', code: '000000'),
    );
  }

  void _complete({required bool verified}) {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) pending.complete(verified);
  }

  Future<void> dispose() async {
    await navigation.close();
    await GetIt.instance.reset();
  }

  /// Pumps the host screen.
  Future<void> pump(WidgetTester tester, {bool withFlow = true}) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = PhoneVerificationTestRouter(this, withFlow: withFlow);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider<NavigationBloc>.value(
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

  /// Presses the host's button, as a join or publish action would. The result
  /// is true once the phone is verified and false when nobody is signed in or
  /// the flow closes without it; calls while one is pending share its result.
  Future<bool> requestVerification() {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) {
      _verify?.call();
      return pending.future;
    }
    final answer = _pending = Completer<bool>();
    _verify?.call();
    return answer.future;
  }

  /// Presses the button and lets the flow open; the result arrives once the
  /// flow closes.
  Future<bool> ensureVerified(WidgetTester tester) async {
    final result = requestVerification();
    await tester.pumpAndSettle();
    return result;
  }
}

class _MockRefreshUser extends Mock implements RefreshCurrentUserUseCase {
  _MockRefreshUser() {
    when(
      () => call(CurrentUserRefresh.loadAndFollow),
    ).thenAnswer((_) async => const Right(null));
  }
}

/// The user repository as the check reads it: the harness's [user], settled.
class _HeldUsers extends Fake implements UserRepository {
  _HeldUsers(this._harness);

  final PhoneVerificationHarness _harness;

  @override
  CurrentUserState get state => CurrentUserState(
    user: _harness.user,
    status: const StateStatus.success(),
  );

  @override
  Stream<CurrentUserState> get changes => const Stream.empty();
}

/// Stands for the app under the phone verification: a button that needs a
/// verified phone.
class PhoneVerificationHostPage extends StatelessWidget {
  const PhoneVerificationHostPage(this.harness, {super.key});

  final PhoneVerificationHarness harness;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: RequirePhoneVerification(
      onVerified: () => harness._complete(verified: true),
      onNotVerified: () => harness._complete(verified: false),
      builder: (context, verify) {
        harness._verify = verify;
        return const Text('Host');
      },
    ),
  );
}

class PhoneVerificationHostRoute extends PageRouteInfo<void> {
  const PhoneVerificationHostRoute() : super(name);

  static const name = 'PhoneVerificationHostRoute';
}

/// `clientAuthPhoneVerificationRoutes` on a root router over a host page; the
/// flow is left out with `withFlow: false`.
class PhoneVerificationTestRouter extends RootStackRouter {
  PhoneVerificationTestRouter(this.harness, {this.withFlow = true});

  final PhoneVerificationHarness harness;
  final bool withFlow;

  late final PageInfo _hostPage = PageInfo(
    PhoneVerificationHostRoute.name,
    builder: (_) => PhoneVerificationHostPage(harness),
  );

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: _hostPage, path: '/', initial: true),
    if (withFlow) ...clientAuthPhoneVerificationRoutes,
  ];
}
