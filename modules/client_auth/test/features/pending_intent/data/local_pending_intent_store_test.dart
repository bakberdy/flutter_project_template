import 'package:client_auth/src/features/pending_intent/data/storage/local_pending_intent_store.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockLocalStorage extends Mock implements LocalStorage {}

void main() {
  late _MockLocalStorage storage;
  late Map<String, String> values;
  late LocalPendingIntentStore store;
  final savedAt = DateTime.utc(2026, 11, 28, 10);

  setUp(() {
    storage = _MockLocalStorage();
    values = {};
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
    store = LocalPendingIntentStore(storage);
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
    PendingDestination.profile('user-9'),
    PendingDestination.request('request-5'),
    PendingAction(type: 'join_event', eventId: 'event-1'),
    PendingAction(type: 'create_event'),
  ];

  for (final intent in intents) {
    test('$intent survives a save and a take', () async {
      await save(intent);

      expect(await at(savedAt, take), intent);
    });
  }

  test('take removes the intent, peek keeps it', () async {
    await save(const PendingDestination.tab(ClientMainTab.myEvents));

    expect(await at(savedAt, peek), isNotNull);
    expect(await at(savedAt, peek), isNotNull);
    expect(await at(savedAt, take), isNotNull);
    expect(await at(savedAt, take), isNull);
    expect(values, isEmpty);
  });

  test('a new intent replaces the old one (R4)', () async {
    await save(const PendingDestination.tab(ClientMainTab.myEvents));
    await save(const PendingAction(type: 'create_event'));

    expect(
      await at(savedAt, take),
      const PendingAction(type: 'create_event'),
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

  test('older than 24 hours is discarded on read (A5)', () async {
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

  test('an intent of an abandoned sign-in is kept up to 24 h (A5)', () async {
    await save(const PendingDestination.tab(ClientMainTab.myEvents));

    // Peeking again and again, as abandoned sign-ins do, keeps it.
    final later = savedAt.add(const Duration(hours: 23));
    expect(await at(later, peek), isNotNull);
    // A later sign-in resumes it.
    expect(
      await at(later, take),
      const PendingDestination.tab(ClientMainTab.myEvents),
    );
  });

  test('25 hours old is discarded', () async {
    await save(const PendingAction(type: 'create_event'));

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
      values[LocalPendingIntentStore.key] = raw;

      expect(await at(savedAt, take), isNull);
      expect(values, isEmpty);
    });
  }

  test('clear removes the intent', () async {
    await save(const PendingDestination.tab(ClientMainTab.profile));

    await store.clear();

    expect(await at(savedAt, peek), isNull);
  });
}
