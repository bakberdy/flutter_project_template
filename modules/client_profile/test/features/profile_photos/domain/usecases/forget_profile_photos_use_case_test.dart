import 'package:client_profile/src/common/domain/repositories/profile_photo_cache_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/forget_profile_photos_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPhotos extends Mock implements ProfilePhotoCacheRepository {}

void main() {
  late _MockPhotos photos;

  setUp(() => photos = _MockPhotos());

  for (final answer in const <Either<Failure, Unit>>[
    Right(unit),
    Left(UnknownFailure(source: 'test')),
  ]) {
    test('clears the photos and returns $answer', () async {
      when(photos.clear).thenAnswer((_) async => answer);

      final result = await ForgetProfilePhotosUseCase(photos)(const NoParams());

      expect(result, answer);
      verify(photos.clear).called(1);
    });
  }
}
