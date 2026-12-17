import 'package:core/core.dart';

/// The file is over 10 MB: the previous photo stays.
final class PhotoTooLargeFailure extends Failure {
  const PhotoTooLargeFailure({required super.source, super.details});
}
