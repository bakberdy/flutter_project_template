import 'package:characters/characters.dart';
import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/mappers/auth_failure_mapper.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:core/core.dart';

/// What the sign-in and the phone-verification repositories share: the
/// token writes, the session-list device label and the error mapping.
class AuthSessionSupport {
  const AuthSessionSupport(this._tokenStorage, this._deviceInfoService);

  /// Contract `AuthDeviceInfo.device_label` limit.
  static const _deviceLabelMaxLength = 128;

  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  /// Stores the pair, refresh token first; on any write failure clears
  /// both, so no half-written session is left behind.
  Future<bool> saveTokens(AuthTokens tokens) async {
    try {
      await _tokenStorage.saveRefreshToken(tokens.refreshToken);
      await _tokenStorage.saveAccessToken(tokens.accessToken);
      return true;
    } on Object {
      try {
        await _tokenStorage.clearTokens();
      } on Object {
        // Nothing more to do: the session stays signed out.
      }
      return false;
    }
  }

  /// The session-list label only: platform and model, no identifier.
  Future<AuthDeviceInfo> device() async {
    final info = await _deviceInfoService.getDeviceInfo();
    final model = info.model.trim();
    return AuthDeviceInfo(
      platform: switch (ClientHeadersProvider.clientPlatform) {
        'ios' => ClientPlatform.ios,
        'android' => ClientPlatform.android,
        // Web and the desktop development builds.
        _ => ClientPlatform.web,
      },
      // By characters, so a surrogate pair or emoji is never split.
      deviceLabel: model.isEmpty
          ? null
          : model.characters.take(_deviceLabelMaxLength).toString(),
    );
  }

  /// The typed failure of [error]; the provider codes are mapped for a
  /// sign-in with [provider] only.
  static Future<Failure> failure(
    Object error,
    String source, {
    IdentityProvider? provider,
  }) async {
    if (error is Exception) {
      return (await error.toFailure(source: source))
          .toAuthFailure(provider: provider);
    }
    // A response that does not match the contract (generated decoders
    // throw errors, not exceptions).
    return InvalidResponseFailure(source: source);
  }
}
