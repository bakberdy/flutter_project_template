import 'dart:async';

import 'package:client_profile/src/features/profile_editor/domain/analytics/profile_editor_events.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Loads what the profile editor shows (BRQ-02 S4.1): the own profile and
/// the cities and interests to choose from, names in the interface
/// language [String] (`ru`, `kk` or `en`). Without a city the profile
/// cannot be saved, so an empty city catalog is an [InvalidResponseFailure].
@lazySingleton
class LoadProfileEditorUseCase extends UseCase<ProfileEditorData, String> {
  LoadProfileEditorUseCase(this._repository, this._catalogs);

  final ProfileEditorRepository _repository;
  final CatalogRepository _catalogs;

  @override
  FutureEither<ProfileEditorData> call(String params) async {
    final (profile, cities, categories) = await (
      _repository.load(),
      _catalogs.cities(languageCode: params),
      _catalogs.categories(languageCode: params),
    ).wait;
    final failure =
        profile.fold<Failure?>((failure) => failure, (_) => null) ??
        cities.fold<Failure?>((failure) => failure, (_) => null) ??
        categories.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return _failed(failure);
    final loadedCities = cities.getOrElse(() => const []);
    if (loadedCities.isEmpty) {
      return _failed(InvalidResponseFailure(source: '$runtimeType'));
    }
    return Right(
      ProfileEditorData(
        profile: profile.getOrElse(() => throw StateError('unreachable')),
        categories: [...categories.getOrElse(() => const [])]
          ..sort((a, b) => a.position.compareTo(b.position)),
        cities: loadedCities,
      ),
    );
  }

  Either<Failure, ProfileEditorData> _failed(Failure failure) {
    unawaited(Analytics.track(ProfileEditorUseCaseEvent.loadFailure(failure)));
    return Left(failure);
  }
}
