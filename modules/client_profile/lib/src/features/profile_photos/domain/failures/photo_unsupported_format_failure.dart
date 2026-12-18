import 'package:core/core.dart';

/// The format is not JPEG, PNG or HEIC, or the file cannot be read as an
/// image: the previous photo stays.
final class PhotoUnsupportedFormatFailure extends Failure {
  const PhotoUnsupportedFormatFailure({required super.source, super.details});
}
