import 'dart:async';

import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/sign_in/presentation/blocs/sign_in/sign_in_bloc.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/get_auth_providers_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/sign_in_with_provider_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/auth_harness.dart';

class _MockProviders extends Mock implements GetAuthProvidersUseCase {}

class _MockSignIn extends Mock implements SignInWithProviderUseCase {}

void main() {
  setUpAll(() {
    AuthHarness.setUpAll();
    registerFallbackValue(IdentityProvider.apple);
    registerFallbackValue(const NoParams());
  });

  late MockAuthRepository repository;
  late _MockProviders providers;
  late _MockSignIn signIn;
  late SignInBloc bloc;

  setUp(() async {
    repository = MockAuthRepository();
    providers = _MockProviders();
    signIn = _MockSignIn();
    when(() => providers(any())).thenAnswer(
      (_) async =>
          const Right([IdentityProvider.apple, IdentityProvider.google]),
    );
    bloc = SignInBloc(providers, RequestSmsCodeUseCase(repository), signIn);
    addTearDown(bloc.close);
    bloc.add(const SignInEvent.started());
    await pumpEventQueue();
  });

  test('offers a button per available provider', () {
    expect(bloc.state.providerButtons, {
      IdentityProvider.apple: ButtonStatus.enabled,
      IdentityProvider.google: ButtonStatus.enabled,
    });
    expect(bloc.state.getCodeButton, ButtonStatus.enabled);
  });

  test('Get code loads and disables the provider buttons; one request per '
      'tap', () async {
    final pending = Completer<SmsCodeRequestResult>();
    when(() => repository.requestSmsCode(any()))
        .thenAnswer((_) => pending.future);

    bloc
      ..add(SignInEvent.numberChanged(kzPhone.nationalNumber))
      ..add(const SignInEvent.codeRequested())
      ..add(const SignInEvent.codeRequested());
    await pumpEventQueue();
    expect(bloc.state.getCodeButton, ButtonStatus.loading);
    expect(
      bloc.state.providerButtons.values,
      everyElement(ButtonStatus.disabled),
    );

    pending.complete(Right(smsCodeRequest(DateTime.utc(2026))));
    await pumpEventQueue();
    verify(() => repository.requestSmsCode(kzPhone)).called(1);
    expect(bloc.state.codeStatus, const StateStatus.success());
    expect(bloc.state.phone, kzPhone);
    // The code step is open: the buttons stay disabled until it closes.
    expect(bloc.state.getCodeButton, ButtonStatus.disabled);

    bloc.add(const SignInEvent.codeStepClosed());
    await pumpEventQueue();
    expect(bloc.state.getCodeButton, ButtonStatus.enabled);
    expect(
      bloc.state.providerButtons.values,
      everyElement(ButtonStatus.enabled),
    );
  });

  test(
    'a failed code request enables the buttons; editing clears it',
    () async {
      const failure = NoConnectionFailure(source: 'test');
      when(() => repository.requestSmsCode(any()))
          .thenAnswer((_) async => const Left(failure));

      bloc
        ..add(SignInEvent.numberChanged(kzPhone.nationalNumber))
        ..add(const SignInEvent.codeRequested());
      await pumpEventQueue();
      expect(bloc.state.codeStatus, const StateStatus.error(failure));
      expect(bloc.state.getCodeButton, ButtonStatus.enabled);

      bloc.add(const SignInEvent.numberChanged('202'));
      await pumpEventQueue();
      expect(bloc.state.codeStatus, const StateStatus.initial());
    },
  );

  test('the device region picks the country; a short number is invalid '
      'until it is edited', () async {
    bloc.add(const SignInEvent.started(region: 'KZ'));
    await pumpEventQueue();
    expect(bloc.state.country, DsCountry.kazakhstan);

    bloc
      ..add(const SignInEvent.countryChanged(DsCountry.unitedKingdom))
      ..add(const SignInEvent.numberChanged('7700'))
      ..add(const SignInEvent.codeRequested());
    await pumpEventQueue();
    expect(bloc.state.country, DsCountry.unitedKingdom);
    expect(bloc.state.number.isInvalid, isTrue);
    expect(bloc.state.number.failure, isA<InvalidPhoneNumberFailure>());
    verifyNever(() => repository.requestSmsCode(any()));

    bloc.add(const SignInEvent.numberChanged('77009'));
    await pumpEventQueue();
    expect(bloc.state.number.isInvalid, isFalse);
  });

  test('a provider sign-in loads its button and disables the others', () async {
    final pending = Completer<Either<Failure, SignInOutcome>>();
    when(() => signIn(any())).thenAnswer((_) => pending.future);

    bloc.add(const SignInEvent.providerRequested(IdentityProvider.google));
    await pumpEventQueue();
    expect(bloc.state.providerButtons, {
      IdentityProvider.apple: ButtonStatus.disabled,
      IdentityProvider.google: ButtonStatus.loading,
    });
    expect(bloc.state.getCodeButton, ButtonStatus.disabled);

    pending.complete(const Left(NoConnectionFailure(source: 'test')));
    await pumpEventQueue();
    expect(bloc.state.providerStatus, isA<ErrorStateStatus>());
    expect(
      bloc.state.providerButtons.values,
      everyElement(ButtonStatus.enabled),
    );
  });

  test('after the registration closes the buttons work again', () async {
    final outcome = RegistrationRequired(
      token: RegistrationToken(value: 'r', expiresAt: DateTime.utc(2026)),
    );
    when(() => signIn(any())).thenAnswer((_) async => Right(outcome));

    bloc.add(const SignInEvent.providerRequested(IdentityProvider.apple));
    await pumpEventQueue();
    expect(bloc.state.outcome, outcome);
    expect(bloc.state.getCodeButton, ButtonStatus.disabled);

    bloc.add(const SignInEvent.followUpClosed());
    await pumpEventQueue();
    expect(bloc.state.outcome, isNull);
    expect(bloc.state.getCodeButton, ButtonStatus.enabled);
  });
}
