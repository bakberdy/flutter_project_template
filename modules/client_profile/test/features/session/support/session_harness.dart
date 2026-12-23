import 'package:client_profile/src/features/session/data/repositories/session_repository_impl.dart';
import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/usecases/acknowledge_session_notice_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/answer_session_prompt_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/change_session_user_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/close_session_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/end_sign_in_push_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_account_state_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_session_ended_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/request_account_deletion_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/see_sign_in_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart';
import 'package:client_profile/src/features/session/presentation/blocs/session/session_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

class MockUsers extends Mock implements UserRepository {}

/// The session over a mocked token storage. It holds the phase between two use
/// cases, as the state of the [SessionBloc] does.
class SessionHarness {
  SessionHarness() {
    when(tokens.clearTokens).thenAnswer((_) async {});
    when(users.forgetSavedUser).thenAnswer((_) async => const Right(null));
  }

  final tokens = MockTokenStorage();
  final users = MockUsers();

  SessionPhase phase = const SessionActive();

  /// Puts the session in [phase].
  // ignore: use_setters_to_change_properties
  void start(SessionPhase phase) => this.phase = phase;

  /// Keeps the phase a use case answered.
  Future<void> run(FutureEither<SessionPhase> answer) async =>
      phase = (await answer).getOrElse(() => fail('the use case failed'));

  /// Keeps the phase a report answered; returns the reloads.
  Future<int> report(FutureEither<SessionReportAnswer> answer) async {
    final result = (await answer).getOrElse(() => fail('the report failed'));
    phase = result.phase;
    return result.reloads;
  }

  RequestAccountDeletionUseCase deletion() => RequestAccountDeletionUseCase(
    SessionRepositoryImpl(tokens, Lock()),
    users,
  );

  /// The real Bloc over the real use cases.
  SessionBloc bloc() => SessionBloc(
    const ReportSessionEndedUseCase(),
    const AnswerSessionPromptUseCase(),
    const AcknowledgeSessionNoticeUseCase(),
    const CloseSessionFlowUseCase(),
    const SeeSignInFlowUseCase(),
    const EndSignInPushUseCase(),
    const StartSessionUseCase(),
    const ChangeSessionUserUseCase(),
    const ReportAccountStateUseCase(),
    deletion(),
  );
}
