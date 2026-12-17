import 'package:equatable/equatable.dart';
import 'package:shared/src/features/auth/domain/entities/account_restriction.dart';
import 'package:shared/src/features/auth/domain/entities/user_role.dart';
import 'package:shared/src/features/auth/domain/entities/user_status.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    required this.isVerified,
    required this.createdAt,
    this.displayName,
    this.restriction,
  });
  final String id;
  final String email;
  final UserRole role;
  final UserStatus status;
  final bool isVerified;
  final DateTime createdAt;

  /// The name others see; null when the source does not carry it.
  final String? displayName;

  /// Why the account is suspended or banned; null for any other status.
  final AccountRestriction? restriction;

  /// This user with [restriction] as the reason of the restriction.
  User withRestriction(AccountRestriction? restriction) => User(
    id: id,
    email: email,
    role: role,
    status: status,
    isVerified: isVerified,
    createdAt: createdAt,
    displayName: displayName,
    restriction: restriction,
  );

  @override
  List<Object?> get props => [
    id,
    email,
    role,
    status,
    isVerified,
    createdAt,
    displayName,
    restriction,
  ];
}
