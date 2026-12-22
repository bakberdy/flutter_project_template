import 'package:characters/characters.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/mappers/registration_failure_mapper.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RegistrationRepository)
class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl(
    this._remoteDataSource,
    this._tokenStorage,
    this._deviceInfoService,
  );

  final RegistrationRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  @override
  FutureEither<String> register(RegistrationSubmission submission) async {
    try {
      final response = await _remoteDataSource.register(
        registrationToken: submission.registrationToken,
        displayName: submission.displayName,
        consents: [
          for (final consent in submission.consents)
            ConsentGrantModel(id: consent.id, version: consent.version),
        ],
        device: await _device(),
      );
      if (!await _saveTokens(response.tokens)) {
        return Left(
          RegistrationSessionNotSavedFailure(source: '$runtimeType.saveTokens'),
        );
      }
      return Right(response.userId);
    } on Object catch (error) {
      return Left(await _failure(error, '$runtimeType.register'));
    }
  }

  /// Stores the pair, refresh token first; on any write failure clears
  /// both, so no half-written session is left behind.
  Future<bool> _saveTokens(SessionTokensModel tokens) async {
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

  /// The session-list label only: platform and model, no identifier. A
  /// failing device lookup never blocks the registration: the label is
  /// then null.
  Future<DeviceDescriptionModel> _device() async {
    String model;
    try {
      model = (await _deviceInfoService.getDeviceInfo()).model.trim();
    } on Object {
      model = '';
    }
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

  Future<Failure> _failure(Object error, String source) async {
    if (error is Exception) {
      return (await error.toFailure(source: source)).toRegistrationFailure();
    }
    // A response that cannot be read throws an error, not an exception.
    return InvalidResponseFailure(source: source);
  }
}
