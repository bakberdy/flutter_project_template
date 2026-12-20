import 'package:characters/characters.dart';
import 'package:client_auth/src/common/data/models/device_description.dart';
import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/features/auth/data/mappers/auth_failure_mapper.dart';
import 'package:client_auth/src/features/auth/data/models/account_restriction_model.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// What the sign-in and the phone-verification repositories share: the
/// token writes, the session-list device label and the error mapping.
class AuthSessionSupport {
  const AuthSessionSupport(this._tokenStorage, this._deviceInfoService);

  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  /// Stores the pair, refresh token first; on any write failure clears
  /// both, so no half-written session is left behind.
  Future<bool> saveTokens(SessionTokens tokens) async {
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

  /// A sign-in stores the tokens before it returns; a new identity keeps
  /// its registration token.
  Future<Either<Failure, SignInOutcome>> outcome(SignInResult response) async {
    switch (response) {
      case SignedInResult(
        :final userId,
        :final tokens,
        :final consentRequired,
        :final restriction,
      ):
        if (!await saveTokens(tokens)) {
          return const Left(
            UnknownFailure(source: 'AuthSessionSupport.saveTokens'),
          );
        }
        return Right(
          SignedIn(
            userId: userId,
            consentRequired: consentRequired,
            restriction: restriction == null
                ? null
                : AccountRestriction(
                    status: switch (restriction.kind) {
                      RestrictionKind.suspended => UserStatus.suspended,
                      RestrictionKind.banned => UserStatus.banned,
                    },
                    reason: restriction.reason,
                    blockedUntil: restriction.blockedUntil,
                  ),
          ),
        );
      case RegistrationRequiredResult(
        :final registrationToken,
        :final expiresAt,
      ):
        return Right(
          RegistrationRequired(
            token: RegistrationToken(
              value: registrationToken,
              expiresAt: expiresAt,
            ),
          ),
        );
    }
  }

  /// The session-list label only: platform and model, no identifier.
  Future<DeviceDescription> device() async {
    final info = await _deviceInfoService.getDeviceInfo();
    final model = info.model.trim();
    return DeviceDescription(
      platform: switch (ClientPlatform.name) {
        'ios' => DevicePlatform.ios,
        'android' => DevicePlatform.android,
        _ => DevicePlatform.other,
      },
      // By characters, so a surrogate pair or emoji is never split.
      label: model.isEmpty
          ? null
          : model.characters.take(DeviceDescription.maxLabelLength).toString(),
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
