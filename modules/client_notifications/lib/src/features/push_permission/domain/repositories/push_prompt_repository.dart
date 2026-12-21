import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What the user already answered about push on this device, so the
/// explanation and the denied banner are shown once.
abstract interface class PushPromptRepository {
  FutureEither<bool> explanationShown();

  FutureEither<Unit> markExplanationShown();

  FutureEither<bool> deniedBannerDismissed();

  FutureEither<Unit> markDeniedBannerDismissed();
}
