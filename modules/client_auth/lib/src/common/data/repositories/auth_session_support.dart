import 'package:characters/characters.dart';
import 'package:client_auth/src/common/data/mappers/auth_failure_mapper.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:core/core.dart';

/// What the sign-in and the phone-verification repositories share: the
/// token writes, the session-list device label and the error mapping.
class AuthSessionSupport {
  const AuthSessionSupport(this._tokenStorage, this._deviceInfoService);

  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  /// Stores the pair, refresh token first; on any write failure clears
  /// both, so no half-written session is left behind.
  Future<bool> saveTokens(SessionTokensModel tokens) async {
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
  Future<DeviceDescriptionModel> device() async {
    final info = await _deviceInfoService.getDeviceInfo();
    final model = info.model.trim();
    return DeviceDescriptionModel(
      platform: switch (ClientPlatform.name) {
        'ios' => DevicePlatform.ios,
        'android' => DevicePlatform.android,
        _ => DevicePlatform.other,
      },
      // By characters, so a surrogate pair or emoji is never split.
      label: model.isEmpty
          ? null
          : model.characters
                .take(DeviceDescriptionModel.maxLabelLength)
                .toString(),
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
    // A response that cannot be read throws an error, not an exception.
    return InvalidResponseFailure(source: source);
  }
}
