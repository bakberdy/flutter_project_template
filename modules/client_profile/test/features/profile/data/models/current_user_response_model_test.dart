import 'package:client_profile/src/features/profile/data/models/current_user_response_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Map<String, dynamic> _json({String status = 'active'}) => {
  'user_id': '6f1c2d3e-0000-4000-8000-000000000001',
  'status': status,
  'display_name': 'Aruzhan',
  'avatar': null,
  'phone': '+77011234567',
  'phone_verified': true,
  'sign_in_methods': <Object>[],
  'settings': <String, Object>{},
  'risk_acknowledgments': <String, Object>{},
  'pending_consents': <Object>[],
  'is_commercial': false,
  'created_at': '2026-11-27T10:00:00Z',
};

void main() {
  test('maps UserAccountResponse onto the User entity', () {
    final user = CurrentUserResponseModel.fromJson(_json()).toEntity();

    expect(
      user,
      User(
        id: '6f1c2d3e-0000-4000-8000-000000000001',
        email: '',
        role: UserRole.user,
        status: UserStatus.active,
        isVerified: true,
        createdAt: DateTime.utc(2026, 11, 27, 10),
        displayName: 'Aruzhan',
      ),
    );
  });

  final statuses = {
    'active': UserStatus.active,
    'suspended': UserStatus.suspended,
    'banned': UserStatus.banned,
    'deletion_requested': UserStatus.deletionRequested,
    'deletion_pending': UserStatus.deletionRequested,
    'deleted': UserStatus.deleted,
  };
  for (final MapEntry(key: status, value: expected) in statuses.entries) {
    test('maps status $status to $expected', () {
      final user = CurrentUserResponseModel.fromJson(
        _json(status: status),
      ).toEntity();

      expect(user.status, expected);
    });
  }

  test('rejects a response without user_id', () {
    expect(
      () => CurrentUserResponseModel.fromJson(_json()..remove('user_id')),
      throwsFormatException,
    );
  });
}
