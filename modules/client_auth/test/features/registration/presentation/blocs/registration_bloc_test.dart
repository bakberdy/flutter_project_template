import 'dart:async';

import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/registration_harness.dart';

class _MockLoad extends Mock implements LoadRegistrationDataUseCase {}

class _MockRegister extends Mock implements RegisterUserUseCase {}

void main() {
  setUpAll(RegistrationHarness.setUpAll);

  late _MockLoad load;
  late _MockRegister registerUser;
  late RegistrationBloc bloc;
  final dateOfBirth = DateTime(2000, 5, 17);

  setUp(() {
    load = _MockLoad();
    registerUser = _MockRegister();
    when(() => load(any())).thenAnswer(
      (_) async => Right(registrationData(categories: [volleyball])),
    );
    when(() => registerUser(any()))
        .thenAnswer((_) async => const Right('user-1'));
    bloc = RegistrationBloc(load, registerUser);
    addTearDown(bloc.close);
  });

  Future<void> started() async {
    bloc.add(const RegistrationEvent.started(languageCode: 'ru'));
    await pumpEventQueue();
  }

  test('starts with both consents unticked (R9)', () {
    expect(bloc.state.c1Granted, isFalse);
    expect(bloc.state.c5Granted, isFalse);
  });

  test('loads in the language and preselects the default city', () async {
    await started();

    verify(() => load('ru')).called(1);
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.cityId, almaty.id);
  });

  test('the guest choices are preselected on the first load (AC11)', () async {
    when(() => load(any())).thenAnswer(
      (_) async => Right(
        registrationData(
          categories: const [volleyball],
          guestChoices: GuestChoices(
            cityId: almaty.id,
            interestIds: [volleyball.id, 'gone'],
          ),
        ),
      ),
    );

    await started();

    expect(bloc.state.cityId, almaty.id);
    expect(bloc.state.interestIds, {volleyball.id});
  });

  test(
    'a guest city the catalog no longer has falls back to the default',
    () async {
      when(() => load(any())).thenAnswer(
        (_) async => Right(
          registrationData(guestChoices: const GuestChoices(cityId: 'gone')),
        ),
      );

      await started();

      expect(bloc.state.cityId, almaty.id);
    },
  );

  test('a failed load can be retried', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => load(any())).thenAnswer((_) async => const Left(failure));
    await started();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));

    when(() => load(any())).thenAnswer((_) async => Right(registrationData()));
    await started();

    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.data, registrationData());
  });

  test('a retry keeps the error while it runs', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => load(any())).thenAnswer((_) async => const Left(failure));
    await started();

    final retry = Completer<Either<Failure, RegistrationData>>();
    when(() => load(any())).thenAnswer((_) => retry.future);
    await started();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));
    expect(bloc.state.retrying, isTrue);

    retry.complete(Right(registrationData()));
    await pumpEventQueue();
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.retrying, isFalse);
  });

  test('a reload in another language wins over the running one', () async {
    final slow = Completer<Either<Failure, RegistrationData>>();
    when(() => load('ru')).thenAnswer((_) => slow.future);
    when(() => load('kk')).thenAnswer((_) async => Right(registrationData()));

    bloc.add(const RegistrationEvent.started(languageCode: 'ru'));
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.started(languageCode: 'kk'));
    await pumpEventQueue();
    slow.complete(Right(registrationData(categories: [volleyball])));
    await pumpEventQueue();

    expect(bloc.state.languageCode, 'kk');
    expect(bloc.state.data, registrationData());
  });

  test('a reload for new documents unticks the consents', () async {
    await started();
    bloc
      ..add(const RegistrationEvent.c1Changed(granted: true))
      ..add(const RegistrationEvent.c5Changed(granted: true))
      ..add(
        const RegistrationEvent.started(
          languageCode: 'ru',
          resetConsents: true,
        ),
      );
    await pumpEventQueue();

    expect(bloc.state.c1Granted, isFalse);
    expect(bloc.state.c5Granted, isFalse);
    expect(bloc.state.loadStatus, const StateStatus.success());
  });

  test('a reload drops interests no longer offered', () async {
    await started();
    bloc.add(
      RegistrationEvent.interestToggled(id: volleyball.id, selected: true),
    );
    when(() => load(any())).thenAnswer((_) async => Right(registrationData()));
    await started();

    expect(bloc.state.interestIds, isEmpty);
  });

  test('a submit after the account is created sends nothing', () async {
    await started();
    bloc
      ..add(const RegistrationEvent.c1Changed(granted: true))
      ..add(RegistrationEvent.dateOfBirthChanged(dateOfBirth))
      ..add(const RegistrationEvent.displayNameChanged('Aigerim'))
      ..add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.success());

    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();

    verify(() => registerUser(any())).called(1);
  });

  test('submits what was entered, once', () async {
    await started();
    final pending = Completer<Either<Failure, String>>();
    when(() => registerUser(any())).thenAnswer((_) => pending.future);
    bloc
      ..add(const RegistrationEvent.c1Changed(granted: true))
      ..add(const RegistrationEvent.c5Changed(granted: true))
      ..add(RegistrationEvent.dateOfBirthChanged(dateOfBirth))
      ..add(const RegistrationEvent.displayNameChanged(' Aigerim '))
      ..add(
        RegistrationEvent.interestToggled(id: volleyball.id, selected: true),
      )
      ..add(const RegistrationEvent.submitted())
      ..add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    pending.complete(const Right('user-1'));
    await pumpEventQueue();

    final params =
        verify(() => registerUser(captureAny())).captured.single
            as RegisterUserParams;
    expect(
      params,
      RegisterUserParams(
        c1Granted: true,
        c5Granted: true,
        documents: currentDocuments,
        dateOfBirth: dateOfBirth,
        displayName: ' Aigerim ',
        interestIds: [volleyball.id],
        cityId: almaty.id,
      ),
    );
    expect(bloc.state.submitStatus, const StateStatus.success());
  });

  test('editing the name clears its error only', () async {
    await started();
    bloc.add(RegistrationEvent.dateOfBirthChanged(dateOfBirth));
    const nameFailure = DisplayNameTooShortFailure(
      minLength: 2,
      source: 'test',
    );
    when(() => registerUser(any()))
        .thenAnswer((_) async => const Left(nameFailure));
    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.error(nameFailure));

    bloc.add(const RegistrationEvent.displayNameChanged('Ai'));
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.initial());

    const blocked = RegistrationBlockedFailure(retryAt: null, source: 'test');
    when(() => registerUser(any()))
        .thenAnswer((_) async => const Left(blocked));
    bloc.add(const RegistrationEvent.submitted());
    await pumpEventQueue();
    bloc.add(const RegistrationEvent.displayNameChanged('Aig'));
    await pumpEventQueue();
    expect(bloc.state.submitStatus, const StateStatus.error(blocked));
  });

  test('an interest can be removed again', () async {
    bloc.add(
      RegistrationEvent.interestToggled(id: volleyball.id, selected: true),
    );
    await pumpEventQueue();
    bloc.add(
      RegistrationEvent.interestToggled(id: volleyball.id, selected: false),
    );
    await pumpEventQueue();

    expect(bloc.state.interestIds, isEmpty);
  });
}
