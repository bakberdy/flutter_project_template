import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  final user = User(
    id: 'user-1',
    email: '',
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

  for (final (banned, status) in [
    (false, UserStatus.suspended),
    (true, UserStatus.banned),
  ]) {
    test('a report with banned: $banned is held as ${status.name}', () {
      final until = DateTime.utc(2026, 12, 25);

      expect(
        AccountRestriction.reported(
          AccountRestrictionReport(
            banned: banned,
            statusReason: 'Spam',
            blockedUntil: until,
          ),
        ),
        AccountRestriction(status: status, reason: 'Spam', blockedUntil: until),
      );
    });
  }

  group('the end shown', () {
    final now = DateTime.utc(2026, 12, 20);

    test('a suspension shows an end still to come', () {
      final until = DateTime.utc(2026, 12, 25);
      expect(
        AccountRestriction(
          status: UserStatus.suspended,
          blockedUntil: until,
        ).endShownAt(now),
        until,
      );
    });

    test('an end that passed, or none, shows nothing', () {
      expect(
        AccountRestriction(
          status: UserStatus.suspended,
          blockedUntil: DateTime.utc(2026, 12),
        ).endShownAt(now),
        isNull,
      );
      expect(
        const AccountRestriction(status: UserStatus.suspended).endShownAt(now),
        isNull,
      );
    });

    test('a ban shows no end', () {
      final ban = AccountRestriction(
        status: UserStatus.banned,
        blockedUntil: DateTime.utc(2026, 12, 25),
      );
      expect(ban.isBan, isTrue);
      expect(ban.endShownAt(now), isNull);
    });
  });
}
