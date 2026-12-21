import 'dart:async';

import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/update_registration_consents_use_case.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/registration_harness.dart';

class _MockLoad extends Mock implements LoadRegistrationDataUseCase {}

class _MockRegister extends Mock implements RegisterUserUseCase {}

void main() {
  setUpAll(() {
    RegistrationHarness.setUpAll();
    registerFallbackValue(const LoadRegistrationDataParams(languageCode: ''));
  });

  late _MockLoad load;
  late _MockRegister registerUser;
  late RegistrationBloc bloc;

  /// The documents the load answers, keeping the ticked ones it was given.
  void answer(Future<Either<Failure, RegistrationData>>? Function()? pending) {
    when(() => load(any())).thenAnswer((invocation) {
      final params =
          invocation.positionalArguments.single as LoadRegistrationDataParams;
      return pending?.call() ??
          Future.value(
            Right(
              RegistrationData(
                consents: currentConsents,
                grantedIds: params.grantedIds,
              ),
            ),
          );
    });
  }

  setUp(() {
    load = _MockLoad();
    registerUser = _MockRegister();
    answer(null);
    when(
      () => registerUser(any()),
    ).thenAnswer((_) async => const Right('user-1'));
    bloc = RegistrationBloc(
      load,
      UpdateRegistrationConsentsUseCase(),
      registerUser,
    );
    addTearDown(bloc.close);
  });

  Future<void> started() async {
    bloc.add(const RegistrationEvent.started(languageCode: 'ru'));
    await pumpEventQueue();
  }

  Future<void> tick(String id, {bool granted = true}) async {
    bloc.add(RegistrationEvent.consentChanged(id: id, granted: granted));
    await pumpEventQueue();
  }

  test('starts with nothing loaded and the buttons disabled', () {
    expect(bloc.state.data, isNull);
    expect(bloc.state.continueButton, ButtonStatus.disabled);
    expect(bloc.state.submitButton, ButtonStatus.disabled);
  });

  test('loads the consents in the language, none ticked', () async {
    await started();

    verify(
      () => load(const LoadRegistrationDataParams(languageCode: 'ru')),
    ).called(1);
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.data, registrationData());
    expect(bloc.state.continueButton, ButtonStatus.disabled);
    expect(bloc.state.submitButton, ButtonStatus.enabled);
  });

  test('a retry keeps the error while Retry loads', () async {
    const failure = NoConnectionFailure(source: 'test');
    answer(() => Future.value(const Left(failure)));
    await started();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));

    final retry = Completer<Either<Failure, RegistrationData>>();
    answer(() => retry.future);
    bloc.add(const RegistrationEvent.retried(languageCode: 'ru'));
    await pumpEventQueue();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));
    expect(bloc.state.retryButton, ButtonStatus.loading);

    retry.complete(Right(registrationData()));
    await pumpEventQueue();
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.retryButton, ButtonStatus.enabled);
  });

  test('a reload in another language wins over the running one', () async {
    final slow = Completer<Either<Failure, RegistrationData>>();
    when(
      () => load(const LoadRegistrationDataParams(languageCode: 'ru')),
    ).thenAnswer((_) => slow.future);
    when(
      () => load(const LoadRegistrationDataParams(languageCode: 'kk')),
    ).thenAnswer((_) async => const Right(RegistrationData(consents: [])));

    bloc.add(const RegistrationEvent.started(languageCode: 'ru'));
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.started(languageCode: 'kk'));
    await pumpEventQueue();
    slow.complete(Right(registrationData()));
    await pumpEventQueue();

    expect(bloc.state.data, const RegistrationData(consents: []));
  });

  test('Continue is enabled once every required consent is ticked', () async {
    await started();

    await tick('terms');
    expect(bloc.state.continueButton, ButtonStatus.disabled);
    await tick('privacy');
    expect(bloc.state.continueButton, ButtonStatus.enabled);
    await tick('terms', granted: false);
    expect(bloc.state.data?.grantedIds, {'privacy'});
    expect(bloc.state.continueButton, ButtonStatus.disabled);
  });

  test('a language reload keeps the ticked consents', () async {
    await started();
    await tick('terms');
    await tick('privacy');

    bloc.add(const RegistrationEvent.started(languageCode: 'kk'));
    await pumpEventQueue();

    expect(bloc.state.data?.grantedIds, {'terms', 'privacy'});
    expect(bloc.state.continueButton, ButtonStatus.enabled);
  });

  test('new document versions untick the consents', () async {
    await started();
    await tick('terms');
    await tick('news');

    bloc.add(const RegistrationEvent.documentsChanged(languageCode: 'ru'));
    await pumpEventQueue();

    expect(bloc.state.data?.grantedIds, isEmpty);
    expect(bloc.state.continueButton, ButtonStatus.disabled);
    expect(bloc.state.loadStatus, const StateStatus.success());
  });

  test('submits what was entered, once, then disables the button', () async {
    await started();
    await tick('terms');
    await tick('news');
    final pending = Completer<Either<Failure, String>>();
    when(() => registerUser(any())).thenAnswer((_) => pending.future);
    bloc
      ..add(const RegistrationEvent.displayNameChanged(' Aigerim '))
      ..add(const RegistrationEvent.submitted())
      ..add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitButton, ButtonStatus.loading);
    pending.complete(const Right('user-1'));
    await pumpEventQueue();

    final params =
        verify(() => registerUser(captureAny())).captured.single
            as RegisterUserParams;
    expect(
      params,
      const RegisterUserParams(
        consents: currentConsents,
        grantedIds: {'terms', 'news'},
        displayName: ' Aigerim ',
      ),
    );
    expect(bloc.state.submitStatus, const StateStatus.success());
    expect(bloc.state.submitButton, ButtonStatus.disabled);
  });

  test('a failed submit enables the button; editing the name clears the '
      'error', () async {
    await started();
    const nameFailure = DisplayNameTooShortFailure(
      minLength: 2,
      source: 'test',
    );
    when(
      () => registerUser(any()),
    ).thenAnswer((_) async => const Left(nameFailure));
    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.error(nameFailure));
    expect(bloc.state.name.failure, nameFailure);
    expect(bloc.state.submitButton, ButtonStatus.enabled);

    bloc.add(const RegistrationEvent.displayNameChanged('Ai'));
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.initial());
    expect(bloc.state.name, const FieldState(value: 'Ai', isDirty: true));
  });
}
