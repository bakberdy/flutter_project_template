import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Holds the registration token in memory only (Story 101.2, D5).
@Singleton(as: RegistrationTokenHolder)
class InMemoryRegistrationTokenHolder implements RegistrationTokenHolder {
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
