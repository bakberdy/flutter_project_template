import 'package:shared/shared.dart';

/// The fields of contract `UserAccountResponse` (`GET /v1/users/me`,
/// `users_get_current_user`) that the session needs, mapped onto the
/// existing [User] entity (Story 101.2).
class CurrentUserResponseModel {
  const CurrentUserResponseModel({
    required this.userId,
    required this.status,
    required this.phoneVerified,
    required this.createdAt,
    this.displayName,
  });

  /// Throws a [FormatException] when a required field is missing or wrong.
  factory CurrentUserResponseModel.fromJson(Map<String, dynamic> json) {
    final userId = json['user_id'];
    final status = json['status'];
    final phoneVerified = json['phone_verified'];
    final createdAt = json['created_at'];
    final displayName = json['display_name'];
    if (userId is! String ||
        status is! String ||
        phoneVerified is! bool ||
        createdAt is! String) {
      throw const FormatException('Invalid UserAccountResponse');
    }
    return CurrentUserResponseModel(
      userId: userId,
      status: status,
      phoneVerified: phoneVerified,
      createdAt: DateTime.parse(createdAt),
      displayName: displayName is String ? displayName : null,
    );
  }

  final String userId;

  /// Contract `AccountStatus`.
  final String status;
  final bool phoneVerified;
  final DateTime createdAt;
  final String? displayName;

  /// The restriction details are not part of this response: the profile
  /// use case adds the held ones (Story 101.6, D2).
  User toEntity() => User(
    id: userId,
    email: '',
    role: UserRole.user,
    status: switch (status) {
      'deletion_requested' ||
      'deletion_pending' => UserStatus.deletionRequested,
      'deleted' => UserStatus.deleted,
      'suspended' => UserStatus.suspended,
      'banned' => UserStatus.banned,
      _ => UserStatus.active,
    },
    isVerified: phoneVerified,
    createdAt: createdAt,
    displayName: displayName,
  );
}
