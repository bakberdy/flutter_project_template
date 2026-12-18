import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:equatable/equatable.dart';

/// The own profile as a data source reports it.
class ProfileRecord extends Equatable {
  const ProfileRecord({
    required this.displayName,
    this.avatarUrl,
    this.phoneNumber,
    this.linkedProvider,
  });

  final String displayName;

  /// Absolute address of the picture, or a `file:` address of one on this
  /// device; null when there is none.
  final String? avatarUrl;

  /// The phone number the account signs in with, as the person knows it.
  final String? phoneNumber;

  /// The provider the account is linked to; null when none is.
  final LinkedProvider? linkedProvider;

  @override
  List<Object?> get props => [
    displayName,
    avatarUrl,
    phoneNumber,
    linkedProvider,
  ];
}
