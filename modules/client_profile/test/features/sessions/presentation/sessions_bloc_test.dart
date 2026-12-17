import 'dart:async';

import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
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

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(<dynamic>[]);
  });

  setUp(() {
    get = _MockGet();
    revoke = _MockRevoke();
    others = _MockOthers();
    when(
      () => get(any()),
    ).thenAnswer((_) async => Right([thisDevice, tablet, browser]));
    bloc = SessionsBloc(get, revoke, others);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> opened() async {
    bloc.add(const SessionsEvent.started());
    await settle();
  }

  test('started loads the sessions; others excludes this device', () async {
    await opened();

    expect(bloc.state.sessions, hasLength(3));
    expect(bloc.state.others.map((s) => s.id), ['s-2', 's-3']);
  });

  test('a failed load shows the error and Retry loads again', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();
    expect(bloc.state.listStatus, isA<ErrorStateStatus>());

    when(() => get(any())).thenAnswer((_) async => Right([thisDevice]));
    bloc.add(const SessionsEvent.refreshed());
    await settle();
    expect(bloc.state.sessions, [thisDevice]);
  });

  test('a retry keeps the failure while it loads; success clears it', () async {
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    final pending = Completer<Either<Failure, List<DeviceSession>>>();
    when(() => get(any())).thenAnswer((_) => pending.future);
    bloc.add(const SessionsEvent.refreshed());
    await settle();
    expect(bloc.state.listStatus.isLoading, isTrue);
    expect(bloc.state.listFailure, isA<NoConnectionFailure>());

    pending.complete(Right([thisDevice]));
    await settle();
    expect(bloc.state.listFailure, isNull);
  });

  test('revoking another device removes its row', () async {
    when(() => revoke(any())).thenAnswer((_) async => const Right(unit));
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-2'));
    await settle();

    expect(bloc.state.sessions.map((s) => s.id), ['s-1', 's-3']);
    expect(bloc.state.signedOutThisDevice, isFalse);
  });

  test('revoking this device signs the user out (Story 101.5)', () async {
    when(() => revoke(any())).thenAnswer((_) async => const Right(unit));
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-1'));
    await settle();

    expect(bloc.state.signedOutThisDevice, isTrue);
  });

  test('a failed revoke keeps the row and reports the failure', () async {
    when(
      () => revoke(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();

    bloc.add(const SessionsEvent.sessionRevokeRequested('s-2'));
    await settle();

    expect(bloc.state.sessions, hasLength(3));
    expect(bloc.state.transientActionFailure, isNotNull);

    bloc.add(const SessionsEvent.transientFailureAcknowledged());
    await settle();
    expect(bloc.state.transientActionFailure, isNull);
  });

  test('"Sign out all other devices" leaves this device only', () async {
    when(() => others(any())).thenAnswer((_) async => const Right(unit));
    await opened();

    bloc.add(const SessionsEvent.revokeOthersRequested());
    await settle();

    expect(bloc.state.sessions, [thisDevice]);
    expect(bloc.state.others, isEmpty);
    expect(bloc.state.revokingOthers, isFalse);
  });

  test('a failure midway reloads what is left', () async {
    when(
      () => others(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    await opened();
    when(() => get(any()))
        .thenAnswer((_) async => Right([thisDevice, browser]));

    bloc.add(const SessionsEvent.revokeOthersRequested());
    await settle();

    expect(bloc.state.sessions.map((s) => s.id), ['s-1', 's-3']);
    expect(bloc.state.transientActionFailure, isNotNull);
  });

  test('with no other device nothing is sent', () async {
    when(() => get(any())).thenAnswer((_) async => Right([thisDevice]));
    await opened();

    bloc.add(const SessionsEvent.revokeOthersRequested());
    await settle();

    verifyNever(() => others(any()));
  });
}
