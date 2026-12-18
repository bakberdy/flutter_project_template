import 'package:equatable/equatable.dart';

/// The token pair of a signed-in session.
class SessionTokens extends Equatable {
  const SessionTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
