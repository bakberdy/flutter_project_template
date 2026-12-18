import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts signed out and signs a person in and out', () {
    final world = SampleWorld();
    expect(world.current, isNull);

    final person = SampleIdentity(userId: 'a', displayName: 'Alex');
    world.current = person;
    expect(world.current, same(person));

    world.current = null;
    expect(world.current, isNull);
  });

  restartTests();

  test('a new identity is an active account that gave no consent', () {
    final person = SampleIdentity(userId: 'a', displayName: 'Alex');

    expect(person.status, SampleAccountStatus.active);
    expect(person.grantedConsents, isEmpty);
    expect(person.deletionDueOn, isNull);
  });
}

class _MemoryStorage implements LocalStorage {
  final Map<String, String> values = {};

  @override
  Future<void> write({required String key, required String value}) async =>
      values[key] = value;

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> delete({required String key}) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();

  @override
  Future<bool> containsKey({required String key}) async =>
      values.containsKey(key);

  @override
  Future<Map<String, String>> readAll() async => {...values};
}

void restartTests() {
  group('after a restart', () {
    late _MemoryStorage storage;

    setUp(() => storage = _MemoryStorage());

    Future<SampleWorld> restart() async {
      final world = SampleWorld();
      await world.restore(storage);
      return world;
    }

    test('the signed-in person and their changes come back', () async {
      final first = await restart();
      final person = SampleIdentity(
        userId: 'a',
        displayName: 'Alex',
        phone: '+12025550143',
        consents: const [SampleWorld.termsConsent],
      );
      first.current = person;
      person.displayName = 'Alex Lee';
      person.grantedConsents.add(SampleWorld.diagnosticsConsent);

      final second = await restart();

      expect(second.current?.userId, 'a');
      expect(second.current?.displayName, 'Alex Lee');
      expect(second.current?.phone, '+12025550143');
      expect(second.current?.grantedConsents, {
        SampleWorld.termsConsent,
        SampleWorld.diagnosticsConsent,
      });
    });

    test('signing out forgets the person', () async {
      final first = await restart();
      first.current = SampleIdentity(userId: 'a', displayName: 'Alex');
      first.current = null;

      expect((await restart()).current, isNull);
    });

    test('an account that waits for its deletion is not kept', () async {
      final first = await restart();
      final person = SampleIdentity(userId: 'a', displayName: 'Alex');
      first.current = person;
      person.status = SampleAccountStatus.deletionPending;

      expect((await restart()).current, isNull);
    });

    test('unreadable data is dropped', () async {
      storage.values[SampleWorld.storageKey] = 'not json';

      expect((await restart()).current, isNull);
      expect(storage.values, isEmpty);
    });
  });
}
