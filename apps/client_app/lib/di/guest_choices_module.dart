import 'package:core/core.dart' show LocalStorage;
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The guest's onboarding choices, kept only on the device and read by the
/// feed, the registration and the first launch (BRQ-01 S1, R2; Story 103.1).
@module
abstract class GuestChoicesModule {
  @lazySingleton
  GuestChoicesStore guestChoicesStore(LocalStorage storage) =>
      LocalGuestChoicesStore(storage);
}
