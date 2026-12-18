import 'package:core/core.dart';

/// Access to the photo library was denied: a full-screen
/// state explains why and offers "Open settings".
final class PhotoAccessDeniedFailure extends Failure {
  const PhotoAccessDeniedFailure({required super.source, super.details});
}
