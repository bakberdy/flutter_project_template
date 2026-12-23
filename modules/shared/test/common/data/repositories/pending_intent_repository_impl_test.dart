import 'dart:async';

import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/common/data/datasources/pending_intent_local_data_source.dart';
import 'package:shared/src/common/data/repositories/pending_intent_repository_impl.dart';
import 'package:shared/src/common/domain/failures/pending_intent_storage_failure.dart';

class _MockLocalStorage extends Mock implements LocalStorage {}

void main() {
  late _MockLocalStorage storage;
  late Map<String, String> values;
  late Talker talker;
  late PendingIntentRepositoryImpl store;
  final savedAt = DateTime.utc(2026, 11, 28, 10);

  setUp(() {
    storage = _MockLocalStorage();
    values = {};
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      values[invocation.namedArguments[#key] as String] =
          invocation.namedArguments[#value] as String;
    });
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (invocation) async => values[invocation.namedArguments[#key] as String],
    );
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer(
      (invocation) async =>
          values.remove(invocation.namedArguments[#key] as String),
    );
    store = PendingIntentRepositoryImpl(
      PendingIntentLocalDataSourceImpl(storage),
      talker,
    );
  });

  Future<T> at<T>(DateTime time, Future<T> Function() body) =>
      withClock(Clock.fixed(time), body);

  Future<void> save(PendingIntent intent) async {
    final saved = await at(savedAt, () => store.save(intent));
    expect(saved, const Right<Failure, Unit>(unit));
  }

  PendingIntent? value(Either<Failure, PendingIntent?> result) =>
      result.getOrElse(() => throw StateError('$result'));

  Future<PendingIntent?> take() => store.take().then(value);

  Future<PendingIntent?> peek() => store.peek().then(value);

  const intents = <PendingIntent>[
    PendingDestination.tab(ClientMainTab.notifications),
    PendingAction(type: 'open_item', argument: 'item-1'),
    PendingAction(type: 'compose'),
  ];

  for (final intent in intents) {
    test('$intent survives a save and a take', () async {
      await save(intent);

      expect(await at(savedAt, take), intent);
    });
  }

  test('take removes the intent, peek keeps it', () async {
    await save(const PendingDestination.tab(ClientMainTab.home));

    expect(await at(savedAt, peek), isNotNull);
    expect(await at(savedAt, peek), isNotNull);
    expect(await at(savedAt, take), isNotNull);
    expect(await at(savedAt, take), isNull);
    expect(values, isEmpty);
  });

  test('a new intent replaces the old one', () async {
    await save(const PendingDestination.tab(ClientMainTab.home));
    await save(const PendingAction(type: 'compose'));

    expect(
      await at(savedAt, take),
      const PendingAction(type: 'compose'),
    );
    expect(await at(savedAt, take), isNull);
  });

  test('exactly 24 hours old is still valid', () async {
    await save(const PendingDestination.tab(ClientMainTab.profile));

    expect(
      await at(savedAt.add(const Duration(hours: 24)), take),
      const PendingDestination.tab(ClientMainTab.profile),
    );
  });

  test('older than 24 hours is discarded on read', () async {
    await save(const PendingDestination.tab(ClientMainTab.profile));

    final late = savedAt.add(const Duration(hours: 24, seconds: 1));
    expect(await at(late, peek), isNull);
    // The expired value was removed by the read.
    expect(values, isEmpty);
  });

  test('a saving time in the future is invalid and removed', () async {
    await save(const PendingDestination.tab(ClientMainTab.profile));

    final earlier = savedAt.subtract(const Duration(minutes: 5));
    expect(await at(earlier, take), isNull);
    expect(values, isEmpty);
  });

  test('an intent of an abandoned sign-in is kept up to 24 h', () async {
    await save(const PendingDestination.tab(ClientMainTab.home));

    // Peeking again and again, as abandoned sign-ins do, keeps it.
    final later = savedAt.add(const Duration(hours: 23));
    expect(await at(later, peek), isNotNull);
    // A later sign-in resumes it.
    expect(
      await at(later, take),
      const PendingDestination.tab(ClientMainTab.home),
    );
  });

  test('25 hours old is discarded', () async {
    await save(const PendingAction(type: 'compose'));

    expect(
      await at(savedAt.add(const Duration(hours: 25)), take),
      isNull,
    );
  });

  for (final raw in [
    'not json',
    '[]',
    '{}',
    '{"kind":"tab","tab":"nowhere","saved_at":"2026-11-28T10:00:00Z"}',
    '{"kind":"tab","tab":"feed","saved_at":"yesterday"}',
    '{"kind":"other","saved_at":"2026-11-28T10:00:00Z"}',
    '{"kind":"action","saved_at":"2026-11-28T10:00:00Z"}',
  ]) {
    test('unreadable $raw reads as empty and is removed (corrupt)', () async {
      values[PendingIntentLocalDataSourceImpl.key] = raw;

      expect(await at(savedAt, take), isNull);
      expect(values, isEmpty);
    });
  }

  test('clear removes the intent', () async {
    await save(const PendingDestination.tab(ClientMainTab.profile));

    await store.clear();

    expect(await at(savedAt, peek), isNull);
  });

  group('save timeout', () {
    testWidgets('a hung write fails after two seconds and is logged', (
      tester,
    ) async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) => Completer<void>().future);

      Either<Failure, Unit>? result;
      unawaited(
        store
            .save(const PendingAction(type: 'compose'))
            .then((value) => result = value),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(result, isNull);

      await tester.pump(const Duration(seconds: 2));

      expect(result?.isLeft(), isTrue);
      expect(
        talker.history.where((data) => data.logLevel == LogLevel.error),
        hasLength(1),
      );
    });

    test('a throwing write is a failure and is logged', () async {
      when(
        () => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async => throw StateError('disk'));

      final result = await store.save(const PendingAction(type: 'compose'));

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<PendingIntentStorageFailure>(),
      );
      expect(
        talker.history.where((data) => data.logLevel == LogLevel.error),
        hasLength(1),
      );
    });
  });
}
