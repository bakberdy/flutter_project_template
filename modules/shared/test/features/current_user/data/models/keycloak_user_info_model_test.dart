import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/models/keycloak_user_info_model/keycloak_user_info_model.dart';

void main() {
  test('reads the claims of Keycloak', () {
    final user = KeycloakUserInfoModel.fromJson(const {
      'sub': 'b3f1c0de',
      'name': 'Aru Test',
      'email': 'customer@example.com',
      'email_verified': true,
      'phone_number_verified': true,
      'created_at': 1767225600000,
    });

    expect(user.id, 'b3f1c0de');
    expect(user.displayName, 'Aru Test');
    expect(user.email, 'customer@example.com');
    expect(user.isVerified, isTrue);
    expect(user.createdAt, DateTime.utc(2026));
    expect(user.status, UserStatus.active);
  });

  test('a verified e-mail is no verified phone, and the optional claims may be '
      'absent', () {
    final user = KeycloakUserInfoModel.fromJson(const {
      'sub': 'b3f1c0de',
      'email_verified': true,
    });

    expect(user.email, isEmpty);
    expect(user.displayName, isNull);
    expect(user.isVerified, isFalse);
    expect(user.createdAt, isNull);
    expect(user.status, UserStatus.active);
  });
}
