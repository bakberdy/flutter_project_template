import 'package:client_auth/src/common/domain/entities/app_version_gate.dart';
import 'package:equatable/equatable.dart';

/// What the checks of the app version have learned so far, so that the next
/// one can reuse it.
class AppUpdateCheck extends Equatable {
  const AppUpdateCheck({this.gate, this.fetchedAt, this.failedAt});

  /// The last answer of the server; null when it sent none.
  final AppVersionGate? gate;

  /// When [gate] came; null before the first answer.
  final DateTime? fetchedAt;

  /// When the last request failed; null after an answer.
  final DateTime? failedAt;

  @override
  List<Object?> get props => [gate, fetchedAt, failedAt];
}
