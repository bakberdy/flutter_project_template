import 'package:equatable/equatable.dart';

/// What a person types to sign in with a password.
///
/// [username] is trimmed by the use case; [password] is used as typed.
class PasswordCredentials extends Equatable {
  const PasswordCredentials({required this.username, required this.password});

  final String username;
  final String password;

  /// The password is never part of a log or an analytics property.
  @override
  List<Object?> get props => [username, password];

  @override
  String toString() => 'PasswordCredentials(username: $username)';
}
