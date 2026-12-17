// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/common/invitation_reports/data/api/invitation_spam_report_api.dart';
import 'package:client_events/src/common/invitations/data/api/invitations_api.dart';
import 'package:client_events/src/common/invitations/data/datasources/invitation_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart' show DioException;

/// A user the invite search can find.
typedef FakeInviteCandidate = ({
  String userId,
  String name,
  bool alreadyMember,
  bool alreadyInvited,
});

/// The active private link of one event.
class FakePrivateLink {
  FakePrivateLink({required this.token, this.expiresAt, this.maxUses});

  String token;
  DateTime? expiresAt;
  int? maxUses;
  int usesCount = 0;
}

/// The `invitations_*` operations and the invitation spam report (BRQ-07
/// S1-S5, R1-R11, A1-A8) played from the [FakeEventWorld]:
///
/// - the private link of an event is for its Organizer only
///   (`NOT_EVENT_ORGANIZER` 403) and only a Private Event has one
///   (`PRIVATE_LINK_PUBLIC_EVENT` 409); one link is active at a time;
/// - a link is `PRIVATE_LINK_INVALID` when revoked, replaced, expired, used up
///   or when the event started, and for a viewer the Organizer blocked;
/// - the preview of a link never carries an address (AC10);
/// - in-app invitations: 30 a day (`INVITATION_DAILY_LIMIT_REACHED`), a
///   cooldown after three spam reports (`INVITATION_COOLDOWN_ACTIVE`), search
///   by display name only (AC16).
class FakeInvitationRemoteDataSource implements InvitationRemoteDataSource {
  FakeInvitationRemoteDataSource(this._world);

  final FakeEventWorld _world;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getPrivateLinkOp = 'invitations.get_private_link';
  static const createPrivateLinkOp = 'invitations.create_private_link';
  static const updatePrivateLinkOp = 'invitations.update_private_link';
  static const regeneratePrivateLinkOp = 'invitations.regenerate_private_link';
  static const revokePrivateLinkOp = 'invitations.revoke_private_link';
  static const getSharePayloadOp = 'invitations.get_share_payload';
  static const previewPrivateLinkOp = 'invitations.preview_private_link';
  static const redeemPrivateLinkOp = 'invitations.redeem_private_link';
  static const searchCandidatesOp = 'invitations.search_candidates';
  static const sendInvitationsOp = 'invitations.send_invitations';
  static const getQuotaOp = 'invitations.get_quota';
  static const listReceivedOp = 'invitations.list_received';
  static const declineInvitationOp = 'invitations.decline_invitation';
  static const reportInvitationSpamOp = 'invitations.report_invitation_spam';

  /// The day's limit of in-app invitations (BRQ-07 R5).
  static const dailyLimit = 30;

  final Map<String, FakePrivateLink> _links = {};
  int _tokenSerial = 0;

  /// Users the search can find.
  List<FakeInviteCandidate> candidates = const [
    (
      userId: 'u-20',
      name: 'Aigerim Sadykova',
      alreadyMember: false,
      alreadyInvited: false,
    ),
    (
      userId: 'u-21',
      name: 'Aigul Nurlanova',
      alreadyMember: false,
      alreadyInvited: false,
    ),
    (
      userId: 'u-22',
      name: 'Timur Bekov',
      alreadyMember: true,
      alreadyInvited: false,
    ),
    (
      userId: 'u-23',
      name: 'Aidos Karimov',
      alreadyMember: false,
      alreadyInvited: true,
    ),
  ];

  /// Invitations the viewer sent today.
  int sentToday = 0;

  /// The inviting restriction the viewer is under, if any.
  ({String reason, DateTime until, bool appealable})? cooldown;

  /// The `recipient_user_ids` of every send, oldest first.
  final List<List<String>> sent = [];

  /// The ids of the invitations the viewer declined, oldest first.
  final List<String> declined = [];

  /// The ids of the invitations the viewer reported as spam, oldest first.
  final List<String> reported = [];

  /// The active link of [eventId], or null.
  FakePrivateLink? linkOf(String eventId) => _links[eventId];

  /// Gives [eventId] an active private link and returns it.
  FakePrivateLink seedLink(
    String eventId, {
    DateTime? expiresAt,
    int? maxUses,
    int usesCount = 0,
  }) {
    final link = FakePrivateLink(
      token: 'tok-${++_tokenSerial}',
      expiresAt: expiresAt,
      maxUses: maxUses,
    )..usesCount = usesCount;
    _links[eventId] = link;
    return link;
  }

  /// Removes the active link of [eventId] (the Organizer revoked it).
  void removeLink(String eventId) => _links.remove(eventId);

  @override
  Future<InvitationPrivateLinkResponse> getPrivateLink(String eventId) async {
    await FakeCallControl.instance.enter(getPrivateLinkOp);
    _organizerEvent(eventId);
    final link = _links[eventId];
    if (link == null) throw _error('PRIVATE_LINK_NOT_FOUND', status: 404);
    return _linkResponse(eventId, link);
  }

  @override
  Future<InvitationPrivateLinkResponse> createPrivateLink(
    String eventId,
    InvitationPrivateLinkCreateRequest body,
  ) async {
    await FakeCallControl.instance.enter(createPrivateLinkOp);
    final event = _organizerEvent(eventId);
    if (event.startedAt(_world.now())) {
      throw _error('EVENT_ALREADY_STARTED', status: 409);
    }
    if (_links[eventId] != null) {
      throw _error('PRIVATE_LINK_ALREADY_ACTIVE', status: 409);
    }
    final link = seedLink(
      eventId,
      expiresAt: body.expiresAt,
      maxUses: body.maxUses,
    );
    return _linkResponse(eventId, link);
  }

  @override
  Future<InvitationPrivateLinkResponse> updatePrivateLink(
    String eventId,
    InvitationPrivateLinkUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updatePrivateLinkOp);
    _organizerEvent(eventId);
    final link = _links[eventId];
    if (link == null) throw _error('PRIVATE_LINK_NOT_FOUND', status: 404);
    final maxUses = body.maxUses;
    if (maxUses != null && maxUses < link.usesCount) {
      throw _error('PRIVATE_LINK_MAX_USES_BELOW_USES', status: 409);
    }
    link
      ..expiresAt = body.expiresAt
      ..maxUses = maxUses;
    return _linkResponse(eventId, link);
  }

  @override
  Future<InvitationPrivateLinkResponse> regeneratePrivateLink(
    String eventId,
  ) async {
    await FakeCallControl.instance.enter(regeneratePrivateLinkOp);
    _organizerEvent(eventId);
    final link = _links[eventId];
    if (link == null) throw _error('PRIVATE_LINK_NOT_FOUND', status: 404);
    link
      ..token = 'tok-${++_tokenSerial}'
      ..usesCount = 0;
    return _linkResponse(eventId, link);
  }

  @override
  Future<void> revokePrivateLink(String eventId) async {
    await FakeCallControl.instance.enter(revokePrivateLinkOp);
    _organizerEvent(eventId);
    if (_links.remove(eventId) == null) {
      throw _error('PRIVATE_LINK_NOT_FOUND', status: 404);
    }
  }

  @override
  Future<InvitationSharePayloadResponse> getSharePayload(
    String eventId,
  ) async {
    await FakeCallControl.instance.enter(getSharePayloadOp);
    _requireSignedIn();
    final event = _world.event(eventId);
    if (event == null || event.blockedByOrganizer) {
      throw _error('EVENT_NOT_FOUND', status: 404);
    }
    final isOrganizer = event.relation == FakeEventRelation.organizer;
    if (event.isPrivate) {
      final link = _links[eventId];
      return InvitationSharePayloadResponse.fromJson({
        'event_id': eventId,
        'link_kind': 'private',
        'has_link': link != null,
        'url': link == null ? null : 'https://example.test/i/${link.token}',
        'subject': event.title,
        // Never the address of a Private Event (BRQ-07 R4).
        'text': link == null
            ? event.title
            : '${event.title}\nhttps://example.test/i/${link.token}',
        'can_manage_link': isOrganizer,
      });
    }
    return InvitationSharePayloadResponse.fromJson({
      'event_id': eventId,
      'link_kind': 'public',
      'has_link': true,
      'url': 'https://example.test/en/e/$eventId',
      'subject': event.title,
      'text':
          '${event.title}\n${event.locationAddress}\n'
          'https://example.test/en/e/$eventId',
      'can_manage_link': false,
    });
  }

  @override
  Future<InvitationPrivateLinkPreviewResponse> previewPrivateLink(
    String token,
  ) async {
    await FakeCallControl.instance.enter(previewPrivateLinkOp);
    final (eventId, event) = _eventOfToken(token);
    if (event.state == 'cancelled') {
      return InvitationPrivateLinkPreviewResponse.fromJson({
        'state': 'cancelled',
        'title': event.title,
        'is_private': true,
      });
    }
    // Title, date, Organizer name and "Private" only (BRQ-07 R6, AC10).
    return InvitationPrivateLinkPreviewResponse.fromJson({
      'state': 'active',
      'title': event.title,
      'start_date': event.startAt.toIso8601String().substring(0, 10),
      'start_at': event.startAt.toUtc().toIso8601String(),
      'organizer_display_name': event.organizerName,
      'is_private': true,
    });
  }

  @override
  Future<InvitationPrivateLinkRedeemResponse> redeemPrivateLink(
    String token,
  ) async {
    await FakeCallControl.instance.enter(redeemPrivateLinkOp);
    _requireSignedIn();
    final (eventId, event) = _eventOfToken(token);
    if (event.state == 'cancelled') {
      return InvitationPrivateLinkRedeemResponse.fromJson({
        'state': 'cancelled',
        'title': event.title,
        'is_private': true,
      });
    }
    final alreadyMember =
        event.relation == FakeEventRelation.organizer ||
        event.relation == FakeEventRelation.going;
    if (!alreadyMember) event.hasJoinRight = true;
    return InvitationPrivateLinkRedeemResponse.fromJson({
      'state': 'accepted',
      'event': _eventRef(event),
      'already_member': alreadyMember,
    });
  }

  @override
  Future<InvitationCandidatePageResponse> searchCandidates(
    String eventId,
    String query,
  ) async {
    await FakeCallControl.instance.enter(searchCandidatesOp);
    _requireSignedIn();
    // By display name only (BRQ-07 R8, AC16).
    final needle = query.trim().toLowerCase();
    final found = [
      for (final candidate in candidates)
        if (needle.isNotEmpty && candidate.name.toLowerCase().contains(needle))
          candidate,
    ];
    return InvitationCandidatePageResponse.fromJson({
      'items': [
        for (final candidate in found)
          {
            'person': {
              'user_id': candidate.userId,
              'display_name': candidate.name,
              'avatar': null,
              'is_deleted': false,
            },
            'already_member': candidate.alreadyMember,
            'already_invited': candidate.alreadyInvited,
          },
      ],
      'pagination': _pagination(),
    });
  }

  @override
  Future<InvitationSendResponse> sendInvitations(
    String eventId,
    List<String> recipientUserIds,
  ) async {
    await FakeCallControl.instance.enter(sendInvitationsOp);
    _requireSignedIn();
    final restriction = cooldown;
    if (restriction != null) {
      throw fakeClientApiError(
        path: '/v1/invitations',
        method: 'POST',
        statusCode: 403,
        errorCode: 'INVITATION_COOLDOWN_ACTIVE',
        blockedUntil: restriction.until,
      );
    }
    if (sentToday + recipientUserIds.length > dailyLimit) {
      throw fakeClientApiError(
        path: '/v1/invitations',
        method: 'POST',
        statusCode: 429,
        errorCode: 'INVITATION_DAILY_LIMIT_REACHED',
        retryAt: _world.now().add(const Duration(days: 1)),
      );
    }
    sentToday += recipientUserIds.length;
    sent.add(List.of(recipientUserIds));
    candidates = [
      for (final candidate in candidates)
        if (recipientUserIds.contains(candidate.userId))
          (
            userId: candidate.userId,
            name: candidate.name,
            alreadyMember: candidate.alreadyMember,
            alreadyInvited: true,
          )
        else
          candidate,
    ];
    return InvitationSendResponse.fromJson({
      'remaining_today': dailyLimit - sentToday,
      'resets_at': _resetsAt(),
    });
  }

  @override
  Future<InvitationQuotaResponse> getQuota() async {
    await FakeCallControl.instance.enter(getQuotaOp);
    _requireSignedIn();
    final restriction = cooldown;
    return InvitationQuotaResponse.fromJson({
      'daily_limit': dailyLimit,
      'sent_today': sentToday,
      'remaining_today': dailyLimit - sentToday,
      'resets_at': _resetsAt(),
      'cooldown': restriction == null
          ? null
          : {
              'cooldown_id': 'cd-1',
              'decision_id': 'dec-1',
              'source': 'spam_reports',
              'reason': restriction.reason,
              'applied_at': _world.now().toUtc().toIso8601String(),
              'until': restriction.until.toUtc().toIso8601String(),
              'appealable': restriction.appealable,
            },
    });
  }

  @override
  Future<InvitationReceivedPageResponse> listReceived(String eventId) async {
    await FakeCallControl.instance.enter(listReceivedOp);
    _requireSignedIn();
    final event = _world.event(eventId);
    final invitation = event?.invitation;
    return InvitationReceivedPageResponse.fromJson({
      'items': [
        if (event != null && invitation != null)
          {
            'invitation_id': invitation.invitationId,
            'event': _eventRef(event),
            'sender': {
              'user_id': invitation.senderId,
              'display_name': invitation.senderName,
              'avatar': null,
              'is_deleted': false,
            },
            'created_at': _world.now().toUtc().toIso8601String(),
          },
      ],
      'pagination': _pagination(),
    });
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    await FakeCallControl.instance.enter(declineInvitationOp);
    _requireSignedIn();
    // Silent: nothing is told to the sender (BRQ-07 R9).
    _eventOfInvitation(invitationId).invitation = null;
    declined.add(invitationId);
  }

  @override
  Future<ReportCaseCreatedResponse> reportInvitationSpam(
    String invitationId, {
    required String idempotencyKey,
  }) async {
    await FakeCallControl.instance.enter(reportInvitationSpamOp);
    _requireSignedIn();
    _eventOfInvitation(invitationId).invitation = null;
    reported.add(invitationId);
    final now = _world.now().toUtc().toIso8601String();
    return ReportCaseCreatedResponse.fromJson({
      'case_id': 'case-1',
      'case_number': 'KZ-0001',
      'kind': 'invitation_spam',
      'status': 'open',
      'created_at': now,
      'due_at': now,
      'review_due_at': now,
      'is_existing': false,
    });
  }

  Map<String, Object?> _pagination() => {
    'page': 1,
    'limit': 30,
    'total_items': 0,
    'total_pages': 1,
    'has_next': false,
    'has_previous': false,
  };

  String _resetsAt() =>
      _world.now().add(const Duration(days: 1)).toUtc().toIso8601String();

  void _requireSignedIn() {
    if (!_world.viewer.isSignedIn) {
      throw _error('UNAUTHORIZED', status: 401);
    }
  }

  /// The event of [eventId] for its Organizer, or the refusal the server
  /// gives anyone else.
  FakeEvent _organizerEvent(String eventId) {
    _requireSignedIn();
    final event = _world.event(eventId);
    if (event == null || event.blockedByOrganizer) {
      throw _error('EVENT_NOT_FOUND', status: 404);
    }
    if (event.relation != FakeEventRelation.organizer) {
      throw _error('NOT_EVENT_ORGANIZER', status: 403);
    }
    if (!event.isPrivate) {
      throw _error('PRIVATE_LINK_PUBLIC_EVENT', status: 409);
    }
    return event;
  }

  FakeEvent _eventOfInvitation(String invitationId) {
    for (final event in _world.events) {
      if (event.invitation?.invitationId == invitationId) return event;
    }
    throw _error('INVITATION_NOT_FOUND', status: 404);
  }

  /// The event a valid [token] belongs to; `PRIVATE_LINK_INVALID` otherwise.
  (String, FakeEvent) _eventOfToken(String token) {
    final now = _world.now();
    for (final entry in _links.entries) {
      final link = entry.value;
      final event = _world.event(entry.key);
      if (link.token != token || event == null) continue;
      final expiresAt = link.expiresAt;
      final maxUses = link.maxUses;
      final expired = expiresAt != null && !now.isBefore(expiresAt);
      final usedUp = maxUses != null && link.usesCount >= maxUses;
      final blocked = _world.viewer.isSignedIn && event.blockedByOrganizer;
      if (expired || usedUp || blocked || event.startedAt(now)) break;
      return (entry.key, event);
    }
    throw _error('PRIVATE_LINK_INVALID', status: 404);
  }

  InvitationPrivateLinkResponse _linkResponse(
    String eventId,
    FakePrivateLink link,
  ) {
    final startAt = _world.event(eventId)?.startAt ?? _world.now();
    final expires = link.expiresAt;
    final validUntil = expires != null && expires.isBefore(startAt)
        ? expires
        : startAt;
    return InvitationPrivateLinkResponse.fromJson({
      'private_link_id': 'pl-$eventId',
      'url': 'https://example.test/i/${link.token}',
      'status': 'active',
      'expires_at': expires?.toUtc().toIso8601String(),
      'max_uses': link.maxUses,
      'uses_count': link.usesCount,
      'valid_until': validUntil.toUtc().toIso8601String(),
      'created_at': _world.now().toUtc().toIso8601String(),
    });
  }

  Map<String, Object?> _eventRef(FakeEvent event) => {
    'event_id': event.eventId,
    'title': event.title,
    'type': event.type,
    'state': event.state,
    'start_at': event.startAt.toUtc().toIso8601String(),
    'end_at': event.endAt.toUtc().toIso8601String(),
  };

  DioException _error(String code, {required int status}) => fakeClientApiError(
    path: '/v1/invitations',
    statusCode: status,
    errorCode: code,
  );
}
