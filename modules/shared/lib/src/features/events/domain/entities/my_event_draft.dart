import 'package:equatable/equatable.dart';

/// The Draft event kept on this device (BRQ-04 S1, A18), as My events lists
/// it (BRQ-08 S1). Only what the list shows; the form owns the rest.
class MyEventDraft extends Equatable {
  const MyEventDraft({this.title = '', this.startAt});

  /// The title typed so far; may be empty.
  final String title;

  /// The chosen start (UTC), if any.
  final DateTime? startAt;

  @override
  List<Object?> get props => [title, startAt];
}

/// Reads the Draft of the signed-in user on this device. The events module
/// implements it, the plans module lists it (BRQ-08 S1 step 1; memlog
/// Coordinator decision): modules share this contract, not each other.
abstract interface class MyEventDraftsSource {
  /// The kept Draft of [ownerId], or null when there is none.
  Future<MyEventDraft?> read(String ownerId);
}
