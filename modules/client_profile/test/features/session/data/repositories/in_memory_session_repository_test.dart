import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;

  setUp(() => harness = SessionHarness());

  test('starts active', () {
    expect(harness.repository.phase, const SessionActive());
  });

  test('emits each change once and ignores an equal phase', () async {
    final seen = <SessionPhase>[];
    harness.repository.changes.listen(seen.add);

    harness.repository
      ..hold(const SessionStarting())
      ..hold(const SessionStarting())
      ..hold(const SessionActive());
    await pumpEventQueue();

    expect(seen, [const SessionStarting(), const SessionActive()]);
    expect(harness.repository.phase, const SessionActive());
  });

  test('clears the tokens of the device', () async {
    final result = await harness.repository.clearTokens();

    expect(result.isRight(), isTrue);
    verify(harness.tokens.clearTokens).called(1);
  });

  test('a token that cannot be cleared is a failure, not a throw', () async {
    when(harness.tokens.clearTokens).thenThrow(StateError('locked'));

    final result = await harness.repository.clearTokens();

    expect(result.isLeft(), isTrue);
    result.fold((failure) => expect(failure, isA<Failure>()), (_) {});
  });
}
