// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_author/event_author_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_author_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `users_get_public_profile` for the Organizer row of the event editor: the
/// public values of one person. [profile] is what the server answers.
class FakeEventAuthorRemoteDataSource implements EventAuthorRemoteDataSource {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'event_author.get';

  /// The profile every user id answers with.
  EventAuthorProfile profile = const EventAuthorProfile(
    displayName: 'Bakha E.',
    isCommercial: false,
    stats: AuthorStats(
      eventsCreated: 24,
      eventsAttended: 12,
      reputation: AuthorReputation(attendanceRatePercent: 80),
    ),
  );

  @override
  Future<EventAuthorProfile> getProfile(String userId) async {
    await FakeCallControl.instance.enter(getOp);
    return profile;
  }
}
