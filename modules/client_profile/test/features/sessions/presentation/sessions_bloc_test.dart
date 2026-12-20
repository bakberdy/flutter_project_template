import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/entities/sessions_change.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_other_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart';
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/session_fixtures.dart';

class _MockGet extends Mock implements GetSessionsUseCase {}

class _MockRevoke extends Mock implements RevokeSessionUseCase {}

class _MockOthers extends Mock implements RevokeOtherSessionsUseCase {}

void main() {
  late _MockGet get;
  late _MockRevoke revoke;
  late _MockOthers others;
  late SessionsBloc bloc;

  final all = SessionList([thisDevice, tablet, browser]);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SessionList());
    registerFallbackValue(
      const RevokeSessionParams(sessions: SessionList(), sessionId: ''),
    );
  });

  setUp(() {
    get = _MockGet();
    revoke = _MockRevoke();
    others = _MockOthers();
    when(() => get(any())).thenAnswer((_) async => Right(all));
    bloc = SessionsBloc(get, revoke, others);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const SessionsEvent.started());
    await settle();
  }

  test('started loads the sessions and enables the buttons', () async {
    await opened();

    expect(bloc.state.sessions, all);
    expect(bloc.state.listStatus.isSuccess, isTrue);
    expect(bloc.state.listShown, isTrue);
    expect(bloc.state.revokeButtons.values, everyElement(ButtonStatus.enabled));
    expect(bloc.state.revokeButtons.keys, all.all.map((s) => s.id));
    expect(bloc.state.revokeOthersButton, ButtonStatus.enabled);
  });

  test('with no other device "sign out all" is disabled', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => Right(SessionList([thisDevice])));
    await opened();

    expect(bloc.state.revokeOthersButton, ButtonStatus.disabled);
  });

  test('a retry keeps the failure while Retry loads', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();
    expect(bloc.state.listStatus, isA<ErrorStateStatus>());
    expect(bloc.state.listShown, isFalse);

    final pending = Completer<Either<Failure, SessionList>>();
    when(() => get(any())).thenAnswer((_) => pending.future);
    bloc.add(const SessionsEvent.retried());
    await settle();
    expect(bloc.state.listStatus, isA<ErrorStateStatus>());
    expect(bloc.state.retryButton, ButtonStatus.loading);

    pending.complete(Right(SessionList([thisDevice])));
    await settle();
    expect(bloc.state.listStatus.isSuccess, isTrue);
    expect(bloc.state.retryButton, ButtonStatus.enabled);
    expect(bloc.state.sessions, SessionList([thisDevice]));
  });

  test('a revoke disables the controls while it runs', () async {
    final pending = Completer<Either<Failure, SessionsChange>>();
    when(() => revoke(any())).thenAnswer((_) => pending.future);
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-2'));
    await settle();
    expect(bloc.state.confirmButton, ButtonStatus.loading);
    expect(bloc.state.cancelButton, ButtonStatus.disabled);
    expect(
      bloc.state.revokeButtons.values,
      everyElement(ButtonStatus.disabled),
    );
    expect(bloc.state.revokeOthersButton, ButtonStatus.disabled);

    pending.complete(
      Right(SessionsChange(sessions: SessionList([thisDevice, browser]))),
    );
    await settle();
    expect(bloc.state.sessions, SessionList([thisDevice, browser]));
    expect(bloc.state.confirmButton, ButtonStatus.enabled);
    expect(bloc.state.cancelButton, ButtonStatus.enabled);
    expect(bloc.state.revokeButtons, {
      thisDevice.id: ButtonStatus.enabled,
      browser.id: ButtonStatus.enabled,
    });
    expect(bloc.state.signedOutThisDevice, isFalse);
  });

  test('revoking this device signs the user out', () async {
    when(() => revoke(any())).thenAnswer(
      (_) async => Right(
        SessionsChange(
          sessions: SessionList([tablet, browser]),
          signedOutThisDevice: true,
        ),
      ),
    );
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-1'));
    await settle();

    expect(bloc.state.signedOutThisDevice, isTrue);
  });

  test('a failed revoke keeps the rows and reports the failure', () async {
    when(
      () => revoke(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-2'));
    await settle();

    expect(bloc.state.sessions, all);
    expect(bloc.state.transientActionFailure, isNotNull);
    expect(bloc.state.confirmButton, ButtonStatus.enabled);

    bloc.add(const SessionsEvent.transientFailureAcknowledged());
    await settle();
    expect(bloc.state.transientActionFailure, isNull);
  });

  test('"Sign out all other devices" shows what is left', () async {
    when(() => others(any())).thenAnswer(
      (_) async => Right(SessionsChange(sessions: SessionList([thisDevice]))),
    );
    await opened();

    bloc.add(const SessionsEvent.revokeOthersRequested());
    await settle();

    expect(bloc.state.sessions, SessionList([thisDevice]));
    expect(bloc.state.revokeOthersButton, ButtonStatus.disabled);
    verify(() => others(all)).called(1);
  });

  test('a failure midway shows what is left and the failure', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => others(any())).thenAnswer(
      (_) async => Right(
        SessionsChange(
          sessions: SessionList([thisDevice, browser]),
          failure: failure,
        ),
      ),
    );
    await opened();

    bloc.add(const SessionsEvent.revokeOthersRequested());
    await settle();

    expect(bloc.state.sessions, SessionList([thisDevice, browser]));
    expect(bloc.state.transientActionFailure, failure);
    expect(bloc.state.revokeOthersButton, ButtonStatus.enabled);
  });
}
