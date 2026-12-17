import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/before_first_join_outcome.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/risk_acknowledgment_state.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/repositories/risk_acknowledgment_repository.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/services/risk_acknowledgment_prompt.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/accept_risk_acknowledgment_use_case.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/ensure_before_first_join_use_case.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/usecases/get_risk_acknowledgment_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../support.dart';

class _MockRepository extends Mock implements RiskAcknowledgmentRepository {}

class _MockPhoneGate extends Mock implements PhoneVerificationGate {}

class _MockPrompt extends Mock implements RiskAcknowledgmentPrompt {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockPhoneGate phone;
  late _MockPrompt prompt;
  late _MockAnalyticsProvider analytics;
  late EnsureBeforeFirstJoinUseCase ensure;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(AcknowledgmentKind.participant);
    registerFallbackValue(<Object>[]);
  });

  setUp(() {
    repository = _MockRepository();
    phone = _MockPhoneGate();
    prompt = _MockPrompt();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    when(() => phone.ensureVerified()).thenAnswer((_) async => true);
    ensure = EnsureBeforeFirstJoinUseCase(
      phoneGate: phone,
      getState: GetRiskAcknowledgmentUseCase(repository),
      prompt: prompt,
    );
  });

  void state(Either<Failure, RiskAcknowledgmentState> result) => when(
    () => repository.getState(AcknowledgmentKind.participant),
  ).thenAnswer((_) async => result);

  group('EnsureBeforeFirstJoinUseCase', () {
    test('a current acknowledgment shows nothing (AC15)', () async {
      state(const Right(currentState));

      final result = await ensure(AcknowledgmentKind.participant);

      expect(
        result,
        const Right<Failure, BeforeFirstJoinOutcome>(
          BeforeFirstJoinOutcome.cleared,
        ),
      );
      verifyNever(() => prompt.show(any()));
    });

    test('a person who backs out of the phone check is declined', () async {
      when(() => phone.ensureVerified()).thenAnswer((_) async => false);

      final result = await ensure(AcknowledgmentKind.participant);

      expect(
        result,
        const Right<Failure, BeforeFirstJoinOutcome>(
          BeforeFirstJoinOutcome.declined,
        ),
      );
      verifyNever(() => repository.getState(any()));
    });

    test('the phone check runs before the acknowledgment', () async {
      state(const Right(staleState));
      when(
        () => prompt.show(any()),
      ).thenAnswer((_) async => const Right(true));

      await ensure(AcknowledgmentKind.participant);

      verifyInOrder([
        () => phone.ensureVerified(),
        () => repository.getState(AcknowledgmentKind.participant),
        () => prompt.show(AcknowledgmentKind.participant),
      ]);
    });

    test('an outdated acknowledgment is shown, accepted: cleared', () async {
      state(const Right(staleState));
      when(
        () => prompt.show(any()),
      ).thenAnswer((_) async => const Right(true));

      final result = await ensure(AcknowledgmentKind.participant);

      expect(
        result,
        const Right<Failure, BeforeFirstJoinOutcome>(
          BeforeFirstJoinOutcome.cleared,
        ),
      );
    });

    test('a screen that cannot open declines the gate', () async {
      state(const Right(staleState));
      when(
        () => prompt.show(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure(source: 'test')));

      final result = await ensure(AcknowledgmentKind.participant);

      expect(
        result,
        const Right<Failure, BeforeFirstJoinOutcome>(
          BeforeFirstJoinOutcome.declined,
        ),
      );
    });

    test('declining the acknowledgment declines the gate (A21)', () async {
      state(const Right(staleState));
      when(
        () => prompt.show(any()),
      ).thenAnswer((_) async => const Right(false));

      final result = await ensure(AcknowledgmentKind.participant);

      expect(
        result,
        const Right<Failure, BeforeFirstJoinOutcome>(
          BeforeFirstJoinOutcome.declined,
        ),
      );
    });

    test('an unreadable state is a failure and shows nothing', () async {
      const failure = NoConnectionFailure(source: 'test');
      state(const Left(failure));

      final result = await ensure(AcknowledgmentKind.participant);

      expect(result, const Left<Failure, BeforeFirstJoinOutcome>(failure));
      verifyNever(() => prompt.show(any()));
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('AcceptRiskAcknowledgmentUseCase', () {
    const params = AcceptRiskAcknowledgmentParams(
      kind: AcknowledgmentKind.participant,
      documents: [termsV1, rulesV1],
    );

    test('sends the shown versions', () async {
      when(
        () => repository.accept(any(), any()),
      ).thenAnswer((_) async => const Right(unit));

      final result = await AcceptRiskAcknowledgmentUseCase(repository)(params);

      expect(result.isRight(), isTrue);
      verify(
        () => repository.accept(AcknowledgmentKind.participant, [
          termsV1,
          rulesV1,
        ]),
      ).called(1);
    });

    test('a failure is tracked once and returned', () async {
      const failure = NoConnectionFailure(source: 'test');
      when(
        () => repository.accept(any(), any()),
      ).thenAnswer((_) async => const Left(failure));

      final result = await AcceptRiskAcknowledgmentUseCase(repository)(params);

      expect(result, const Left<Failure, Unit>(failure));
      verify(() => analytics.track(any())).called(1);
    });
  });
}
