import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The model reads snake case keys and writes back what it read.
void main() {
  test('account', () {
    final json = {
      'id': 'user-1',
      'email': '',
      'status': 'active',
      'is_verified': true,
      'created_at': '2026-01-01T00:00:00.000Z',
      'display_name': 'Aida',
    };

    final account = AccountModel.fromJson(json);

    expect(account.status, UserStatus.active);
    expect(account.restriction, isNull);
    expect(account.toJson(), json);
  });
}
