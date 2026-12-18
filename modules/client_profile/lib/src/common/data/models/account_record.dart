import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// The signed-in account as the data source reports it.
class AccountRecord extends Equatable {
  const AccountRecord({
    required this.userId,
    required this.status,
    required this.phoneVerified,
    required this.createdAt,
    this.displayName,
  });

  final String userId;
  final UserStatus status;
  final bool phoneVerified;
  final DateTime createdAt;
  final String? displayName;

  @override
  List<Object?> get props => [
    userId,
    status,
    phoneVerified,
    createdAt,
    displayName,
  ];
}
