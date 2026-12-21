import 'package:client_profile/src/features/session/data/repositories/in_memory_session_repository.dart';
import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

class MockRestrictions extends Mock implements AccountRestrictionRepository {}

class MockUsers extends Mock implements UserRepository {}

/// The real in-memory session repository over a mocked token storage, with
/// a helper to put the session in a phase.
class SessionHarness {
  SessionHarness() {
    when(tokens.clearTokens).thenAnswer((_) async {});
    when(users.forgetSavedUser).thenAnswer((_) async => const Right(null));
    repository = InMemorySessionRepository(tokens);
  }

  final tokens = MockTokenStorage();
  final restrictions = MockRestrictions();
  final users = MockUsers();
  late final InMemorySessionRepository repository;

  SessionPhase get phase => repository.phase;

  void start(SessionPhase phase) => repository.hold(phase);
}
