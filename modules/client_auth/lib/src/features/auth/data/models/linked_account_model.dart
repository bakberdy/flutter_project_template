import 'package:equatable/equatable.dart';

/// An account that owns a phone number a signed-in person tries to verify.
class LinkedAccountModel extends Equatable {
  const LinkedAccountModel({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    this.isDeleted = false,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final bool isDeleted;

  @override
  List<Object?> get props => [userId, displayName, avatarUrl, isDeleted];
}
