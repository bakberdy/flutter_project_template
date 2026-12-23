import 'dart:async';

import 'package:client_profile/src/features/session/data/repositories/session_repository_impl.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  late Lock sessionLock;
  late SessionRepositoryImpl repository;

  setUp(() {
    harness = SessionHarness();
    sessionLock = Lock();
    repository = SessionRepositoryImpl(harness.tokens, sessionLock);
  });

  test('clears the tokens of the device', () async {
    final result = await repository.clearTokens();

    expect(result.isRight(), isTrue);
    verify(harness.tokens.clearTokens).called(1);
  });

  test('clears the pair a running renewal saves', () async {
    final renewed = Completer<void>();
    String? stored = 'old';
    when(harness.tokens.clearTokens).thenAnswer((_) async => stored = null);
    final renewal = sessionLock.synchronized(() async {
      await renewed.future;
      stored = 'new';
    });

    final cleared = repository.clearTokens();
    await pumpEventQueue();
    renewed.complete();
    await renewal;
    await cleared;

    expect(stored, isNull);
  });

  test('a token that cannot be cleared is a failure, not a throw', () async {
    when(harness.tokens.clearTokens).thenThrow(StateError('locked'));

    final result = await repository.clearTokens();

    expect(result.isLeft(), isTrue);
    result.fold((failure) => expect(failure, isA<Failure>()), (_) {});
  });
}
