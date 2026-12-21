import 'package:client_profile/src/features/account_status/data/repositories/in_memory_account_restriction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  late InMemoryAccountRestrictionRepository holder;

  setUp(() => holder = InMemoryAccountRestrictionRepository());

  test('holds nothing at first', () => expect(holder.current, isNull));

  test('holds the latest restriction', () {
    const first = AccountRestriction(status: UserStatus.suspended);
    const second = AccountRestriction(
      status: UserStatus.banned,
      reason: 'Fraud',
    );

    holder.hold(first);
    expect(holder.current, first);

    holder.hold(second);
    expect(holder.current, second);
  });

  test('clear drops the restriction', () {
    holder
      ..hold(const AccountRestriction(status: UserStatus.banned))
      ..clear();

    expect(holder.current, isNull);
  });
}
