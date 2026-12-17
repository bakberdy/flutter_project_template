import 'dart:async';

import 'package:client_auth/src/features/risk_acknowledgment/presentation/navigation/client_risk_acknowledgment_prompt.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockOpenPath extends Mock {
  Future<bool?> call(String path);
}

void main() {
  late _MockOpenPath openPath;
  late ClientRiskAcknowledgmentPrompt prompt;

  setUp(() {
    openPath = _MockOpenPath();
    prompt = ClientRiskAcknowledgmentPrompt(openPath: openPath.call);
  });

  test('opens the path and completes with the answer', () async {
    when(() => openPath(any())).thenAnswer((_) async => true);

    final answer = await prompt.show(AcknowledgmentKind.organizer);

    expect(answer, const Right<Failure, bool>(true));
    verify(
      () => openPath(ClientAuthPaths.riskAcknowledgmentFor('organizer')),
    ).called(1);
  });

  test('calls made while it is open share the answer', () async {
    final result = Completer<bool?>();
    when(() => openPath(any())).thenAnswer((_) => result.future);

    final first = prompt.show(AcknowledgmentKind.participant);
    final second = prompt.show(AcknowledgmentKind.participant);
    result.complete(false);

    expect(await first, const Right<Failure, bool>(false));
    expect(await second, const Right<Failure, bool>(false));
    verify(() => openPath(any())).called(1);
  });

  test('a closed screen (null result) counts as declined', () async {
    when(() => openPath(any())).thenAnswer((_) async => null);

    expect(
      await prompt.show(AcknowledgmentKind.participant),
      const Right<Failure, bool>(false),
    );
  });

  test('a failing push is a failure and the prompt stays usable', () async {
    when(() => openPath(any())).thenThrow(StateError('no router'));

    expect(
      (await prompt.show(AcknowledgmentKind.participant)).isLeft(),
      isTrue,
    );

    when(() => openPath(any())).thenAnswer((_) async => true);
    expect(
      await prompt.show(AcknowledgmentKind.participant),
      const Right<Failure, bool>(true),
    );
  });
}
