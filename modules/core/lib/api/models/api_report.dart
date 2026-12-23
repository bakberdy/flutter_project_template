import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/models/session_end_reason.dart';
import 'package:equatable/equatable.dart';

/// What the API layer tells the app beside the answer of a request. The
/// request itself still ends as before.
sealed class ApiReport extends Equatable {
  const ApiReport();

  @override
  List<Object?> get props => const [];
}

/// The session ended and the tokens are gone. A refused request that was sent
/// without a token is reported like this too, every time: only the app knows
/// whether anyone was signed in.
final class SessionEndedReport extends ApiReport {
  const SessionEndedReport(this.reason);

  final SessionEndReason reason;

  @override
  List<Object?> get props => [reason];
}

/// An answer shows the account is restricted or pending deletion.
final class AccountStateApiReport extends ApiReport {
  const AccountStateApiReport(this.report);

  final AccountStateReport report;

  @override
  List<Object?> get props => [report];
}

/// An answer shows the whole service is unavailable, the signal of planned
/// maintenance.
final class ServiceUnavailableReport extends ApiReport {
  const ServiceUnavailableReport();
}
