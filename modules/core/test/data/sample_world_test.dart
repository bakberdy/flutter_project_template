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

  test('a new identity is an active account that gave no consent', () {
    final person = SampleIdentity(userId: 'a', displayName: 'Alex');

    expect(person.status, SampleAccountStatus.active);
    expect(person.grantedConsents, isEmpty);
    expect(person.deletionDueOn, isNull);
  });
}
