import 'package:client_profile/src/features/profile_photos/data/datasources/photo_picker_data_source.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/photo_selection_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PhotoSelectionRepository)
class PhotoSelectionRepositoryImpl implements PhotoSelectionRepository {
  const PhotoSelectionRepositoryImpl(this._dataSource);

  static const _accessDeniedCodes = {
    'photo_access_denied',
    'camera_access_denied',
  };

  final PhotoPickerDataSource _dataSource;

  @override
  FutureEither<AppPickedFile?> select({
    required PhotoSource source,
    required String editorTitle,
  }) async {
    try {
      return Right(
        await _dataSource.select(source: source, editorTitle: editorTitle),
      );
    } on PlatformException catch (error) {
      if (_accessDeniedCodes.contains(error.code)) {
        return Left(PhotoAccessDeniedFailure(source: '$runtimeType.select'));
      }
      return Left(UnknownFailure(source: '$runtimeType.select'));
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.select'));
    }
  }
}
