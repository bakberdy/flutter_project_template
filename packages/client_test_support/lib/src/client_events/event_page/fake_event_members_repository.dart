// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_page/domain/entities/event_member.dart';
import 'package:client_events/src/features/event_page/domain/repositories/event_members_repository.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show DioException;

/// `GET /v1/events/{event_id}/participants` (BRQ-05 S6, R11, AC13): the list
/// of names and avatars is for the Organizer and joined participants only.
/// Anyone else, and a guest, is refused (`NOT_EVENT_MEMBER` 403); the
/// Organizer comes first. Pages of 100, as the contract allows.
///
/// Faked at the repository contract: the module's repository calls the
/// generated client directly, there is no data source contract to replace.
class FakeEventMembersRepository implements EventMembersRepository {
  FakeEventMembersRepository(this._world);

  final FakeEventWorld _world;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'event_members.list';

  /// The pages asked for, oldest first.
  final List<int> pages = [];

  /// The contract's largest page.
  static const pageSize = 100;

  @override
  FutureEither<EventMemberPage> list(
    String eventId, {
    required int page,
  }) async {
    try {
      await FakeCallControl.instance.enter(listOp);
      pages.add(page);
      final event = _world.event(eventId);
      final viewer = _world.viewer;
      final isMember =
          viewer.isSignedIn &&
          event != null &&
          (event.relation == FakeEventRelation.organizer ||
              event.relation == FakeEventRelation.going);
      if (!isMember) {
        throw fakeClientApiError(
          path: '/v1/events/$eventId/participants',
          statusCode: 403,
          errorCode: 'NOT_EVENT_MEMBER',
        );
      }
      final everyone = <EventMember>[
        EventMember(
          userId: 'u-9',
          name: event.organizerName,
          isOrganizer: true,
        ),
        if (event.relation == FakeEventRelation.going)
          EventMember(
            userId: viewer.userId ?? 'user-1',
            name: 'You Yourself',
            isOrganizer: false,
          ),
        for (final other in event.others)
          EventMember(
            userId: other.userId,
            name: other.name,
            isOrganizer: false,
          ),
      ];
      final from = (page - 1) * pageSize;
      final to = (from + pageSize).clamp(0, everyone.length);
      return Right(
        EventMemberPage(
          members: from >= everyone.length
              ? const []
              : everyone.sublist(from, to),
          hasNext: to < everyone.length,
        ),
      );
    } on DioException catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.list'));
    }
  }
}
