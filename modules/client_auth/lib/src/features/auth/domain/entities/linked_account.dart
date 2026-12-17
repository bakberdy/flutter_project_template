import 'package:equatable/equatable.dart';

/// The account that already owns a verified phone number (contract
/// `PersonRef`, BRQ-01 A12).
class LinkedAccount extends Equatable {
  const LinkedAccount({
    required this.userId,
    required this.displayName,
    required this.isDeleted,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;

  /// Null when the account has no photo.
  final String? avatarUrl;

  final bool isDeleted;

  @override
  List<Object?> get props => [userId, displayName, avatarUrl, isDeleted];
}
