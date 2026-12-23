import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The profile photos this device holds, whoever they belong to.
abstract interface class ProfilePhotoCacheRepository {
  /// Drops them from memory and deletes the photo files. The memory is empty
  /// as soon as the call returns its future, so nothing built after it shows
  /// an old photo.
  FutureEither<Unit> clear();
}
