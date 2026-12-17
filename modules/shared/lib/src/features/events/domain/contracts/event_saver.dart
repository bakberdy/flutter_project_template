import 'package:core/core.dart';

/// Saves an event of the signed-in user, or removes it from the saved ones
/// (BRQ-03 S1.4, A5; Q-SAVE), for modules that do not own saving (the feed
/// card, Story M-08). The events module implements it.
abstract interface class EventSaver {
  /// The saved state the server holds after the change.
  FutureEither<bool> setSaved(String eventId, {required bool saved});
}
