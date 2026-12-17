import 'package:characters/characters.dart';
import 'package:client_auth/src/features/registration/data/api/registration_api.dart'
    as api;
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/mappers/registration_failure_mapper.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_submission.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/repositories/registration_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: RegistrationRepository)
class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl(
    this._remoteDataSource,
    this._tokenStorage,
    this._deviceInfoService,
  );

  /// Contract `UserRegistrationDevice.device_label` limit.
  static const _deviceLabelMaxLength = 128;

  final RegistrationRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final DeviceInfoService _deviceInfoService;

  @override
  FutureEither<String> register(RegistrationSubmission submission) async {
    try {
      final response = await _remoteDataSource.register(
        api.UserRegistrationRequest(
          registrationToken: submission.registrationToken,
          consents: api.UserRegistrationConsents(
            c1Granted: api.UserRegistrationConsentsC1Granted.true2,
            c5Granted: submission.c5Granted,
            documents: [
              for (final document in submission.documents)
                api.UserDocumentVersion(
                  documentType: _documentType(document.type),
                  version: document.version,
                ),
            ],
          ),
          dateOfBirth: _date(submission.dateOfBirth),
          displayName: submission.displayName,
          interestIds: submission.interestIds,
          cityId: submission.cityId,
          device: await _device(),
        ),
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
  /// both, so no half-written session is left behind (D6).
  Future<bool> _saveTokens(api.UserSessionTokens tokens) async {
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
  Future<api.UserRegistrationDevice> _device() async {
    String model;
    try {
      model = (await _deviceInfoService.getDeviceInfo()).model.trim();
    } on Object {
      model = '';
    }
    return api.UserRegistrationDevice(
      platform: switch (ClientHeadersProvider.clientPlatform) {
        'ios' => api.ClientPlatform.ios,
        'android' => api.ClientPlatform.android,
        // Web and the desktop development builds.
        _ => api.ClientPlatform.web,
      },
      // By characters, so a surrogate pair or emoji is never split.
      deviceLabel: model.isEmpty
          ? null
          : model.characters.take(_deviceLabelMaxLength).toString(),
    );
  }

  static api.LegalDocumentType _documentType(LegalDocumentType type) =>
      switch (type) {
        LegalDocumentType.termsOfService =>
          api.LegalDocumentType.termsOfService,
        LegalDocumentType.privacyPolicy => api.LegalDocumentType.privacyPolicy,
        LegalDocumentType.personalDataConsent =>
          api.LegalDocumentType.personalDataConsent,
        LegalDocumentType.consentC5Marketing =>
          api.LegalDocumentType.consentC5Marketing,
      };

  /// The contract `date` format, `YYYY-MM-DD`, of the calendar date.
  static String _date(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<Failure> _failure(Object error, String source) async {
    if (error is Exception) {
      return (await error.toFailure(source: source)).toRegistrationFailure();
    }
    // A response that does not match the contract (generated decoders
    // throw errors, not exceptions).
    return InvalidResponseFailure(source: source);
  }
}
