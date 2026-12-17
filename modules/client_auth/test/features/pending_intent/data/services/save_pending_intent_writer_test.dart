import 'dart:async';

import 'package:client_auth/src/features/pending_intent/data/services/save_pending_intent_writer.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/save_pending_intent_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockSave extends Mock implements SavePendingIntentUseCase {}

void main() {
  const intent = PendingAction(type: PendingAction.createEventType);

  late _MockSave save;
  late Talker talker;
  late SavePendingIntentWriter writer;

  setUpAll(() => registerFallbackValue(intent));

  setUp(() {
    save = _MockSave();
    talker = Talker();
    writer = SavePendingIntentWriter(save, talker);
  });

  List<TalkerData> logged() =>
      talker.history.where((data) => data.logLevel == LogLevel.error).toList();

  test('write completes once the intent is saved', () async {
    final saved = <PendingIntent>[];
    final gate = Completer<void>();
    when(() => save(any())).thenAnswer((invocation) async {
      await gate.future;
      saved.add(invocation.positionalArguments.first as PendingIntent);
      return const Right(unit);
    });

    var done = false;
    unawaited(writer.write(intent).then((_) => done = true));
    await pumpEventQueue();
    expect(done, isFalse);

    gate.complete();
    await pumpEventQueue();

    expect(saved, [intent]);
    expect(done, isTrue);
    expect(logged(), isEmpty);
  });

  test('a failure of the save is logged and does not throw', () async {
    when(
      () => save(any()),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 'test')));

    await writer.write(intent);

    expect(logged(), hasLength(1));
    expect(logged().single.message, startsWith('Pending intent not saved'));
  });

  test('a throwing save is logged and does not throw', () async {
    when(() => save(any())).thenAnswer((_) async => throw StateError('disk'));

    await writer.write(intent);

    expect(logged(), hasLength(1));
    expect(logged().single.message, 'Pending intent save failed');
    expect(logged().single.exception, isA<StateError>());
  });

  testWidgets('a hung save lets the flow go on after the timeout', (
    tester,
  ) async {
    when(() => save(any()))
        .thenAnswer((_) => Completer<Either<Failure, Unit>>().future);

    var done = false;
    unawaited(writer.write(intent).then((_) => done = true));
    await tester.pump(const Duration(seconds: 1));
    expect(done, isFalse);

    await tester.pump(const Duration(seconds: 2));

    expect(done, isTrue);
    expect(logged().single.exception, isA<TimeoutException>());
  });

  test('a second write while one runs is ignored', () async {
    final gate = Completer<Either<Failure, Unit>>();
    when(() => save(any())).thenAnswer((_) => gate.future);

    final first = writer.write(intent);
    final second = writer.write(intent);
    gate.complete(const Right(unit));
    await Future.wait([first, second]);

    verify(() => save(any())).called(1);
  });

  test('a write after the previous one ended saves again', () async {
    when(() => save(any())).thenAnswer((_) async => const Right(unit));

    await writer.write(intent);
    await writer.write(intent);

    verify(() => save(any())).called(2);
  });
}
