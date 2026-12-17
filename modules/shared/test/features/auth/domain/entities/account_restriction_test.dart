import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  final user = User(
    id: 'user-1',
    email: '',
    role: UserRole.user,
    status: UserStatus.suspended,
    isVerified: true,
    createdAt: DateTime.utc(2026),
  );

  test('a user has no restriction until one is added', () {
    const restriction = AccountRestriction(
      status: UserStatus.suspended,
      reason: 'Spam',
    );

    expect(user.restriction, isNull);
    expect(user.withRestriction(restriction).restriction, restriction);
    expect(user.withRestriction(restriction).id, user.id);
    expect(user.withRestriction(restriction), isNot(user));
  });

  test('a restriction is a suspension or a ban only', () {
    expect(
      () => AccountRestriction(status: UserStatus.active),
      throwsA(isA<AssertionError>()),
    );
  });
}
