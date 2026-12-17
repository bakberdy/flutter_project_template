import 'package:core/core.dart';

/// The file is over 10 MB (BRQ-02 R12, A14, A19): the previous photo stays.
final class PhotoTooLargeFailure extends Failure {
  const PhotoTooLargeFailure({required super.source, super.details});
}
