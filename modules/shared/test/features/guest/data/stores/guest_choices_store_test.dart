import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockStorage extends Mock implements LocalStorage {}

void main() {
  late _MockStorage storage;
  late Map<String, String> data;
  late LocalGuestChoicesStore store;

  setUp(() {
    storage = _MockStorage();
    data = {};
    when(() => storage.read(key: any(named: 'key'))).thenAnswer(
      (invocation) async => data[invocation.namedArguments[#key] as String],
    );
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      data[invocation.namedArguments[#key] as String] =
          invocation.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((
      invocation,
    ) async {
      data.remove(invocation.namedArguments[#key]);
    });
    store = LocalGuestChoicesStore(storage);
  });

  test('before the onboarding nothing is done and nothing chosen', () async {
    expect((await store.isOnboardingDone()).value, isFalse);
    expect((await store.read()).value.isEmpty, isTrue);
  });

  test('finishing keeps the choices on the device and marks it done', () async {
    (await store.finish(
      const GuestChoices(cityId: 'almaty', interestIds: ['a', 'b']),
    )).value;

    expect((await store.isOnboardingDone()).value, isTrue);
    final choices = (await store.read()).value;
    expect(choices.cityId, 'almaty');
    expect(choices.interestIds, ['a', 'b']);
  });

  test('skipping stores nothing but marks the onboarding done', () async {
    (await store.finish(
      const GuestChoices(cityId: 'almaty', interestIds: ['a']),
    )).value;

    (await store.finish(null)).value;

    expect((await store.isOnboardingDone()).value, isTrue);
    expect((await store.read()).value.isEmpty, isTrue);
  });

  test('an unreadable interest list reads as none', () async {
    data[LocalGuestChoicesStore.interestsKey] = '{not json';
    data[LocalGuestChoicesStore.cityKey] = 'almaty';

    final choices = (await store.read()).value;

    expect(choices.cityId, 'almaty');
    expect(choices.interestIds, isEmpty);
  });

  test('clear forgets everything', () async {
    (await store.finish(const GuestChoices(cityId: 'almaty'))).value;

    (await store.clear()).value;

    expect((await store.isOnboardingDone()).value, isFalse);
    expect((await store.read()).value.isEmpty, isTrue);
  });
}

extension _EitherValue<T> on Either<Failure, T> {
  T get value => getOrElse(() => throw StateError('$this'));
}
