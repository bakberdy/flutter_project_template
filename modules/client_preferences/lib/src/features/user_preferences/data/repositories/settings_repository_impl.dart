import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/settings_remote_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/data/mappers/settings_mapper.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._remote);

  final SettingsRemoteDataSource _remote;

  @override
  FutureEither<SettingsData> load() => _run('load', () async {
    try {
      final (settings, consents) = await (
        _remote.getSettings(),
        _remote.getConsents(),
      ).wait;
      return (settings, consents).toEntity();
    }
    // The parallel wait of two requests wraps the failure in an Error; it is
    // unwrapped here and mapped like any other failure.
    // ignore: avoid_catching_errors
    on ParallelWaitError<
      (UserSettingsResponse?, UserConsentsResponse?),
      (AsyncError?, AsyncError?)
    > catch (error) {
      // Report the request's own failure (offline, server error), not the
      // wrapper the parallel wait throws.
      final failed = error.errors.$1 ?? error.errors.$2;
      if (failed == null) rethrow;
      Error.throwWithStackTrace(failed.error, failed.stackTrace);
    }
  });

  @override
  FutureEither<Unit> setFeedPersonalized({required bool personalized}) =>
      _run('setFeedPersonalized', () async {
        await _remote.updateSettings(
          UserSettingsUpdateRequest(
            feedMode: personalized
                ? UserFeedMode.personalized
                : UserFeedMode.nonPersonalized,
          ),
        );
        return unit;
      });

  @override
  FutureEither<ConsentState> recordConsent({
    required ConsentKind kind,
    required bool granted,
    required ConsentState current,
  }) => _run('recordConsent', () async {
    final response = await _remote.recordConsent(
      UserConsentRequest(
        consentType: switch (kind) {
          ConsentKind.location => UserConsentType.c2,
          ConsentKind.marketing => UserConsentType.c5,
        },
        granted: granted,
        method: UserConsentRequestMethod.settings,
        documents: [
          for (final document in current.documents)
            UserDocumentVersion(
              documentType: LegalDocumentType.fromJson(document.type),
              version: document.version,
            ),
        ],
      ),
    );
    return switch (kind) {
      ConsentKind.location => response.c2.toEntity(),
      ConsentKind.marketing => response.c5.toEntity(),
    };
  });

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.$operation'));
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
