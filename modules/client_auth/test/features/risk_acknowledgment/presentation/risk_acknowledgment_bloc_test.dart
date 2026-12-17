import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart'
    as domain;
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/accept_risk_acknowledgment_use_case.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/get_risk_acknowledgment_use_case.dart';
import 'package:client_auth/src/features/risk_acknowledgment/presentation/blocs/risk_acknowledgment/risk_acknowledgment_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support.dart';

class _MockGet extends Mock implements GetRiskAcknowledgmentUseCase {}

class _MockAccept extends Mock implements AcceptRiskAcknowledgmentUseCase {}

void main() {
  late _MockGet get;
  late _MockAccept accept;
  late RiskAcknowledgmentBloc bloc;

  setUpAll(() {
    registerFallbackValue(AcknowledgmentKind.participant);
    registerFallbackValue(
      const AcceptRiskAcknowledgmentParams(
        kind: AcknowledgmentKind.participant,
        documents: [],
      ),
    );
  });

  setUp(() {
    get = _MockGet();
    accept = _MockAccept();
    bloc = RiskAcknowledgmentBloc(AcknowledgmentKind.participant, get, accept);
  });

  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('loads the documents; the box starts unticked (S6.2)', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(staleState));

    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.documents, staleState.documents);
    expect(bloc.state.checked, isFalse);
    expect(bloc.state.accepted, isFalse);
  });

  test('an already current acknowledgment is accepted at once', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(currentState));

    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    expect(bloc.state.accepted, isTrue);
  });

  test('a failed load can be retried', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => get(any())).thenAnswer((_) async => const Left(failure));

    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));

    when(() => get(any())).thenAnswer((_) async => const Right(staleState));
    bloc.add(const RiskAcknowledgmentEvent.retried());
    await settle();
    expect(bloc.state.loadStatus, const StateStatus.success());
  });

  test('a retry keeps the error while it runs', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => get(any())).thenAnswer((_) async => const Left(failure));
    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    final retry = Completer<Either<Failure, domain.RiskAcknowledgmentState>>();
    when(() => get(any())).thenAnswer((_) => retry.future);
    bloc.add(const RiskAcknowledgmentEvent.retried());
    await settle();
    expect(bloc.state.loadStatus, const StateStatus.error(failure));
    expect(bloc.state.retrying, isTrue);

    retry.complete(const Right(staleState));
    await settle();
    expect(bloc.state.loadStatus, const StateStatus.success());
    expect(bloc.state.retrying, isFalse);
  });

  test('submit without the box does nothing', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(staleState));
    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    bloc.add(const RiskAcknowledgmentEvent.submitted());
    await settle();

    verifyNever(() => accept(any()));
  });

  test('submit sends the shown versions and ends accepted', () async {
    when(() => get(any())).thenAnswer((_) async => const Right(staleState));
    when(() => accept(any())).thenAnswer((_) async => const Right(unit));
    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    bloc
      ..add(const RiskAcknowledgmentEvent.checkChanged(checked: true))
      ..add(const RiskAcknowledgmentEvent.submitted());
    await settle();

    expect(bloc.state.accepted, isTrue);
    verify(
      () => accept(
        const AcceptRiskAcknowledgmentParams(
          kind: AcknowledgmentKind.participant,
          documents: [termsV1, rulesV1],
        ),
      ),
    ).called(1);
  });

  test('a failed save keeps the box and is reported', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(() => get(any())).thenAnswer((_) async => const Right(staleState));
    when(() => accept(any())).thenAnswer((_) async => const Left(failure));
    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    bloc
      ..add(const RiskAcknowledgmentEvent.checkChanged(checked: true))
      ..add(const RiskAcknowledgmentEvent.submitted());
    await settle();

    expect(bloc.state.accepted, isFalse);
    expect(bloc.state.checked, isTrue);
    expect(bloc.state.submitStatus, const StateStatus.error(failure));
  });

  test('a newer document version reloads the documents (A22)', () async {
    const stale = BackendFailure(
      source: 'test',
      message: 'x',
      details: FailureDetails(
        statusCode: 409,
        errorCode: 'DOCUMENT_VERSION_NOT_CURRENT',
      ),
    );
    when(() => get(any())).thenAnswer((_) async => const Right(staleState));
    when(() => accept(any())).thenAnswer((_) async => const Left(stale));
    bloc.add(const RiskAcknowledgmentEvent.started());
    await settle();

    bloc
      ..add(const RiskAcknowledgmentEvent.checkChanged(checked: true))
      ..add(const RiskAcknowledgmentEvent.submitted());
    await settle();
    await settle();

    verify(() => get(any())).called(2);
    expect(bloc.state.checked, isFalse);
  });
}
