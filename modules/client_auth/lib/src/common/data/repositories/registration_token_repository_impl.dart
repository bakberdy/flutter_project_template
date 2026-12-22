import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';

/// Holds the registration token in memory only.
@Singleton(as: RegistrationTokenRepository)
class InMemoryRegistrationTokenRepository
    implements RegistrationTokenRepository {
  RegistrationToken? _token;

  @override
  RegistrationToken? get current {
    final token = _token;
    if (token == null || !token.isExpiredAt(clock.now())) return token;
    _token = null;
    return null;
  }

  @override
  void hold(RegistrationToken token) => _token = token;

  @override
  void clear() => _token = null;
}
