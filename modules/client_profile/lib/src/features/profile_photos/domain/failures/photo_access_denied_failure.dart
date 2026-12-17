import 'package:core/core.dart';

/// Access to the photo library was denied (BRQ-02 A20): a full-screen
/// state explains why and offers "Open settings".
final class PhotoAccessDeniedFailure extends Failure {
  const PhotoAccessDeniedFailure({required super.source, super.details});
}
