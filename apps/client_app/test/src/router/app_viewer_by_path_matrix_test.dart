import 'package:auto_route/auto_route.dart';
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

/// What a path does for a viewer, on the real `App` (real `ClientAppRouter`,
/// real `ClientAppRouteGuard`) over the fake environment.
sealed class Outcome {
  const Outcome();
}

/// The screen is built: one of [routes] is on the active chain.
class Content extends Outcome {
  const Content(this.routes);
  final List<String> routes;
}

/// The sign-in flow opens, the screen of the path is never built and no
/// request of it is sent; [pending] is what the guest resumes after sign-in.
class SignIn extends Outcome {
  const SignIn({this.pending});
  final PendingIntent? pending;
}

/// The registration wall [route] is shown in place of the screen.
class Wall extends Outcome {
  const Wall(this.route);
  final String route;
}

/// Nothing opens: the shell stays on the Feed. A page that opens and closes
/// itself (an acknowledgment already given) may read its own state first:
/// [requestsAllowed].
class Refused extends Outcome {
  const Refused({this.requestsAllowed = false});
  final bool requestsAllowed;
}

/// The full-screen account state [route] replaces the whole app.
class AccountState extends Outcome {
  const AccountState(this.route);
  final String route;
}

/// The page needs route arguments a path cannot carry (an object, not a
/// string), so it is not opened by path for this viewer.
class NeedsArguments extends Outcome {
  const NeedsArguments();
}

/// Not asserted: the requirements are silent (listed in the report).
class Unasserted extends Outcome {
  const Unasserted();
}

/// One path of the app and what each viewer gets.
class PathRow {
  const PathRow(
    this.template, {
    required this.brq,
    required this.guest,
    required this.signedIn,
    this.unverified,
    this.restricted,
  });

  /// The route template as the router declares it.
  final String template;
  final String brq;
  final Outcome guest;
  final Outcome signedIn;

  /// Signed in with an unverified phone; [signedIn] when null.
  final Outcome? unverified;

  /// Suspended or banned; the full-screen state when null.
  final Outcome? restricted;
}

const _restrictedState = AccountState('AccountRestrictedRoute');
const _deletionState = AccountState('AccountDeletionRoute');

const _profileTabIntent = PendingDestination.tab(ClientMainTab.profile);
const _createEventIntent = PendingAction(type: PendingAction.createEventType);

/// Every path of the app (the router is walked in
/// [_allRouterTemplates], so a new path fails the coverage test until it
/// has a row here).
const List<PathRow> _rows = [
  // BRQ-01 S1, R1: a guest sees the feed, search and event pages.
  PathRow(
    ClientEventsPaths.eventPage,
    brq: 'BRQ-01 S1, R1, AC2',
    guest: Content([EventPageRoute.name]),
    signedIn: Content([EventPageRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.privateInvite,
    brq: 'BRQ-01 S10; BRQ-07 A2',
    guest: Content([PrivateInviteRoute.name]),
    signedIn: Content([PrivateInviteRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.guestComplaint,
    brq: 'BRQ-01 A6',
    guest: Content([GuestComplaintRoute.name]),
    signedIn: Content([GuestComplaintRoute.name]),
  ),
  PathRow(
    ClientPreferencesPaths.legalDocuments,
    brq: 'BRQ-14 S2.4, AC5; restricted session',
    guest: Content([LegalDocumentsRoute.name]),
    signedIn: Content([LegalDocumentsRoute.name]),
    restricted: Content([LegalDocumentsRoute.name]),
  ),
  PathRow(
    ClientPreferencesPaths.legalDocument,
    brq: 'BRQ-14 S2.4, AC5; restricted session',
    guest: Content([LegalDocumentRoute.name]),
    signedIn: Content([LegalDocumentRoute.name]),
    restricted: Content([LegalDocumentRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.reportForm,
    brq: 'BRQ-01 A6; BRQ-11',
    guest: Content([GuestComplaintRoute.name]),
    signedIn: Content([ReportFormRoute.name]),
  ),
  PathRow(
    '/onboarding',
    brq: 'BRQ-01 S1 step 1',
    guest: Content([OnboardingRoute.name]),
    signedIn: Unasserted(),
  ),
  // BRQ-01 S11, AC20: a guest meets the registration wall.
  PathRow(
    ClientProfilePaths.publicProfile,
    brq: 'BRQ-01 S11, R17, AC20',
    guest: Wall(ProfileWallRoute.name),
    signedIn: Content([PublicProfileRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.requestDetail,
    brq: 'BRQ-02 S8, A18',
    guest: Wall(RequestWallRoute.name),
    signedIn: Content([RequestDetailRoute.name, MyRequestsRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.profileWall,
    brq: 'BRQ-01 S11 (the wall is for a guest)',
    guest: Wall(ProfileWallRoute.name),
    signedIn: Refused(),
  ),
  PathRow(
    ClientProfilePaths.requestWall,
    brq: 'BRQ-02 A18 (the wall is for a guest)',
    guest: Wall(RequestWallRoute.name),
    signedIn: Refused(),
  ),
  // BRQ-01 S2, A27: an account action opens the auth wall with its pending
  // action.
  PathRow(
    ClientChatsPaths.chat,
    brq: 'BRQ-01 S2, R4; BRQ-09 AC3',
    guest: SignIn(
      pending: PendingAction(type: PendingAction.openChatType, eventId: 'e-1'),
    ),
    signedIn: Content([ChatRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.eventEditor,
    brq: 'BRQ-01 A27, AC22',
    guest: SignIn(pending: _createEventIntent),
    signedIn: Content([EventEditorRoute.name]),
  ),
  PathRow(
    '/create-event/place',
    brq: 'BRQ-01 A27 (a step of the form)',
    guest: SignIn(pending: _createEventIntent),
    signedIn: Content([EventPlacePickerRoute.name]),
  ),
  PathRow(
    '/create-event/place/detail',
    brq: 'BRQ-01 A27 (a step of the form)',
    guest: SignIn(pending: _createEventIntent),
    // Opened from the place picker with its arguments: the path alone does
    // not open it for a signed-in user.
    signedIn: NeedsArguments(),
  ),
  PathRow(
    '/create-event/address',
    brq: 'BRQ-01 A27 (a step of the form)',
    guest: SignIn(pending: _createEventIntent),
    signedIn: Content([EventAddressSearchRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.block,
    brq: 'BRQ-01 R1; BRQ-11',
    guest: SignIn(),
    signedIn: Content([BlockConfirmationRoute.name]),
  ),
  // BRQ-01 R1: nothing else shows to a guest (the account pages resume on the
  // Profile tab).
  PathRow(
    ClientProfilePaths.myRequests,
    brq: 'BRQ-01 R1, S11; BRQ-02 S8',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([MyRequestsRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.dataExport,
    brq: 'BRQ-01 R1, S11; BRQ-02 S6',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([DataExportRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.deleteAccount,
    brq: 'BRQ-01 R1, S11; BRQ-02 S5',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([DeleteAccountRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.devices,
    brq: 'BRQ-01 R1, S11, A19',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([SessionsRoute.name]),
  ),
  PathRow(
    ClientProfilePaths.commercial,
    brq: 'BRQ-01 R1, S11; BRQ-02 S7',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([CommercialRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.blockedUsers,
    brq: 'BRQ-01 R1, S11; BRQ-11',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([BlockedUsersRoute.name]),
  ),
  PathRow(
    ClientNotificationsPaths.settings,
    brq: 'BRQ-01 R1, S11; BRQ-10',
    guest: SignIn(pending: _profileTabIntent),
    signedIn: Content([NotificationSettingsRoute.name]),
  ),
  PathRow(
    '/event-participants/:eventId',
    brq: 'BRQ-01 R1; BRQ-05',
    guest: SignIn(),
    signedIn: Content([EventOrganizerRoute.name]),
  ),
  PathRow(
    '/event-cancel/:eventId',
    brq: 'BRQ-01 R1; BRQ-04',
    guest: SignIn(),
    signedIn: Content([EventCancelRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.privateLink,
    brq: 'BRQ-01 R1; BRQ-07',
    guest: SignIn(),
    signedIn: Content([PrivateLinkRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.popularPlaces,
    brq: 'BRQ-01 R1; BRQ-03 S1 step 6',
    guest: SignIn(),
    signedIn: Content([PopularPlacesRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.placePage,
    brq: 'BRQ-01 R1; BRQ-03 A12, AC13',
    guest: SignIn(),
    signedIn: Content([PlacePageRoute.name]),
  ),
  PathRow(
    ClientEventsPaths.inviteUsers,
    brq: 'BRQ-01 S2 (Invite users); BRQ-07',
    guest: SignIn(),
    signedIn: Content([InviteUsersRoute.name]),
  ),
  PathRow(
    ClientAttendancePaths.eventQr,
    brq: 'BRQ-01 R1; BRQ-06',
    guest: SignIn(),
    signedIn: Content([EventQrRoute.name]),
  ),
  PathRow(
    ClientAttendancePaths.checkOff,
    brq: 'BRQ-01 R1; BRQ-06',
    guest: SignIn(),
    signedIn: Content([CheckOffRoute.name]),
  ),
  PathRow(
    ClientAttendancePaths.scanner,
    brq: 'BRQ-01 R1; BRQ-06',
    guest: Refused(),
    signedIn: Content([ScannerRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.reportCase,
    brq: 'BRQ-01 R1; BRQ-11 S5; restricted session',
    guest: SignIn(),
    signedIn: Content([ReportCaseRoute.name]),
    restricted: Content([ReportCaseRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.decision,
    brq: 'BRQ-01 R1; BRQ-11 S6; restricted session',
    guest: SignIn(),
    signedIn: Content([ModerationDecisionRoute.name]),
    restricted: Content([ModerationDecisionRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.automatedDecision,
    brq: 'BRQ-01 R1; BRQ-11 S6; restricted session',
    guest: SignIn(),
    signedIn: Content([AutomatedDecisionRoute.name]),
    restricted: Content([AutomatedDecisionRoute.name]),
  ),
  PathRow(
    ClientSafetyPaths.appeal,
    brq: 'BRQ-01 A19; spec 101-6 D5',
    guest: SignIn(),
    signedIn: Content([AppealFormRoute.name]),
    restricted: Content([AppealFormRoute.name]),
  ),
  // Gates: only for a signed-in user who needs them.
  PathRow(
    ClientAuthPaths.phoneVerification,
    brq: 'BRQ-01 R6, A12',
    guest: Refused(),
    signedIn: Refused(),
    unverified: Content([PhoneVerificationWrapperRoute.name]),
  ),
  PathRow(
    '/verify-phone/phone',
    brq: 'BRQ-01 R6, A12 (step of the verification)',
    guest: Refused(),
    signedIn: Refused(),
    unverified: Content([PhoneVerificationWrapperRoute.name]),
  ),
  PathRow(
    '/verify-phone/code',
    brq: 'BRQ-01 R6, A12 (step of the verification)',
    guest: Refused(),
    signedIn: Refused(),
    unverified: NeedsArguments(),
  ),
  PathRow(
    '/verify-phone/link',
    brq: 'BRQ-01 R6, A12 (step of the verification)',
    guest: Refused(),
    signedIn: Refused(),
    unverified: NeedsArguments(),
  ),
  PathRow(
    ClientAuthPaths.riskAcknowledgment,
    brq: 'BRQ-05 (risk acknowledgment, already given)',
    guest: Refused(),
    signedIn: Refused(requestsAllowed: true),
  ),
  // BRQ-01 AC22, S5: the sign-in flow and the registration are real root
  // routes. A signed-in user whose session is intact never meets them (D6);
  // after the session ended they open (pinned in `app_sign_in_behaviour_test`).
  PathRow(
    ClientAuthPaths.signIn,
    brq: 'BRQ-01 AC22 (the sign-in flow is a route; refused when signed in)',
    guest: Content([AuthWrapperRoute.name]),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signIn}/phone',
    brq: 'BRQ-01 AC22 (the first step: the flow itself)',
    guest: Content([AuthWrapperRoute.name]),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signIn}/code',
    brq: 'BRQ-01 AC22 (a later step needs the phone step first)',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    ClientAuthPaths.signUp,
    brq: 'BRQ-01 S5 (the registration is a route; refused when signed in)',
    // The registration starts without an identity and falls back to the
    // sign-in flow, where a new person registers after the phone check.
    guest: Content([RegistrationRoute.name, AuthWrapperRoute.name]),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signUp}/consents',
    brq: 'BRQ-01 S5 (the first step: the registration itself)',
    guest: Content([RegistrationRoute.name, AuthWrapperRoute.name]),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signUp}/birth-date',
    brq: 'BRQ-01 S5 (a later step needs the earlier ones)',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signUp}/stop',
    brq: 'BRQ-01 S5 (a later step needs the earlier ones)',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '${ClientAuthPaths.signUp}/profile',
    brq: 'BRQ-01 S5 (a later step needs the earlier ones)',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    ClientProfilePaths.deletionNotice,
    brq: 'BRQ-01 A19 (a refused sign-in)',
    guest: Content([DeletionNoticeRoute.name]),
    signedIn: Refused(),
  ),
  // The root and its children: the shell and its tabs. They are not deep
  // links: pushed by path they leave the shell on the Feed (the tab walls are
  // pinned in the shell tests).
  PathRow(
    '/splash',
    brq: 'BRQ-01 R18',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/restricted',
    brq: 'BRQ-01 A19',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/deletion',
    brq: 'BRQ-01 A19',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home',
    brq: 'BRQ-01 R18',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/',
    brq: 'BRQ-01 R18',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/my-events',
    brq: 'BRQ-01 R18, S11',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/notifications',
    brq: 'BRQ-01 R18, S11',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile',
    brq: 'BRQ-01 R18, S11',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile/',
    brq: 'BRQ-01 R18, S11',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile/editor',
    brq: 'BRQ-01 R1; BRQ-02 S3',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile/settings',
    brq: 'BRQ-01 R1; BRQ-02 S9',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile/appearance',
    brq: 'BRQ-01 R1; BRQ-02 S9',
    guest: Refused(),
    signedIn: Refused(),
  ),
  PathRow(
    '/home/profile/locale',
    brq: 'BRQ-01 R1; BRQ-14',
    guest: Refused(),
    signedIn: Refused(),
  ),
];

/// Every full path template of the real router.
List<String> _allRouterTemplates() {
  final harness = PathNavigationHarness();
  final out = <String>[];
  void walk(List<AutoRoute> routes, String prefix) {
    for (final route in routes) {
      final path = route.path.startsWith('/')
          ? route.path
          : '${prefix == '/' ? '' : prefix}/${route.path}';
      final full = path.replaceAll('//', '/');
      out.add(full);
      walk(route.children ?? const <AutoRoute>[], full);
    }
  }

  walk(harness.router.routes, '');
  return out..remove('/');
}

/// A concrete path for [template] (`:param` filled with a sample).
String _concrete(String template) {
  final path = template.replaceAllMapped(RegExp(r':(\w+)'), (m) {
    final name = m.group(1) ?? 'id';
    return name == 'kind' ? 'participant' : '${name.substring(0, 1)}-1';
  });
  if (path == ClientSafetyPaths.reportForm) return '$path?kind=platform';
  if (path.startsWith('/block/')) return '$path?name=Aida';
  return path;
}

/// The operations of the fakes the screens of the guarded paths call first.
const _guardedOps = <String>[
  FakeRequestsRemoteDataSource.summaryOp,
  FakeRequestsRemoteDataSource.listOp,
  FakeRequestsRemoteDataSource.detailOp,
  FakeDataExportRemoteDataSource.getOp,
  FakeDataExportRemoteDataSource.requestOp,
  FakeAccountDeletionRemoteDataSource.previewOp,
  FakeAccountDeletionRemoteDataSource.requestOp,
  FakeSessionsRemoteDataSource.listOp,
  FakePublicProfileRemoteDataSource.getOp,
  FakeOwnProfileRemoteDataSource.getOp,
  FakeNotificationSettingsRemoteDataSource.getOp,
  FakeEventPageRemoteDataSource.getEventOp,
  FakeInvitationRemoteDataSource.getPrivateLinkOp,
  FakeInvitationRemoteDataSource.searchCandidatesOp,
  FakeEventRosterRemoteDataSource.rosterOp,
  FakeJoinRequestRemoteDataSource.listOp,
  FakeEventEditRemoteDataSource.getOp,
  FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
];

const _allOperations = 'all operations';

Map<String, int> _withoutTotal(Map<String, int> counts) => {
  for (final entry in counts.entries)
    if (entry.key != _allOperations) entry.key: entry.value,
};

/// How many requests reached the guarded fakes; for a guest also every
/// operation of every fake and every request no fake answers (a signed-in
/// shell loads its tabs on its own).
Map<String, int> _requestCounts(ClientAppHandle app) => {
  for (final op in _guardedOps) op: FakeCallControl.instance.calls(op),
  if (!app.environment.viewer.isSignedIn)
    'unfaked': app.environment.apiRequestsWithoutFake.length,
  // Every operation of every fake, not only the guarded ones above.
  _allOperations: FakeCallControl.instance.totalCalls,
};

Future<PendingIntent?> _pendingIntent(WidgetTester tester) async {
  final either = await tester.runAsync(() => sl<PendingIntentStore>().peek());
  return either?.fold((_) => null, (intent) => intent);
}

Outcome _outcomeFor(PathRow row, ClientViewer viewer) {
  if (!viewer.isSignedIn) return row.guest;
  switch (viewer.status) {
    case ClientAccountStatus.suspended || ClientAccountStatus.banned:
      return row.restricted ?? _restrictedState;
    case ClientAccountStatus.deletionPending || ClientAccountStatus.deleted:
      return _deletionState;
    case ClientAccountStatus.active:
      return viewer.phoneVerified
          ? row.signedIn
          : (row.unverified ?? row.signedIn);
  }
}

Future<void> _expectOutcome(
  WidgetTester tester,
  ClientAppHandle app,
  Outcome outcome, {
  required Map<String, int> before,
  required String reason,
}) async {
  final chain = app.routeChain;
  switch (outcome) {
    case Content(:final routes):
      expect(routes.any(app.shows), isTrue, reason: '$reason: chain $chain');
    case SignIn(:final pending):
      expect(
        app.shows(AuthWrapperRoute.name),
        isTrue,
        reason: '$reason: the sign-in flow opens, chain $chain',
      );
      expect(
        await _pendingIntent(tester),
        pending,
        reason: '$reason: the pending intent',
      );
      expect(_requestCounts(app), before, reason: '$reason: no request');
    case Wall(:final route):
      expect(app.shows(route), isTrue, reason: '$reason: chain $chain');
      expect(_requestCounts(app), before, reason: '$reason: no request');
    case Refused(:final requestsAllowed):
      expect(chain, [
        'RootNavigationRoute',
        'MainNavigationRoute',
        'FeedTabRoute',
      ], reason: '$reason: nothing opens');
      // A refused path may land on a second shell, which loads its Feed.
      if (!requestsAllowed) {
        expect(
          _withoutTotal(_requestCounts(app)),
          _withoutTotal(before),
          reason: '$reason: no request',
        );
      }
    case AccountState(:final route):
      expect(chain, ['RootNavigationRoute', route], reason: reason);
      expect(_requestCounts(app), before, reason: '$reason: no request');
    case Unasserted() || NeedsArguments():
      break;
  }
}

void main() {
  test('the matrix has a row for every path of the router and no other', () {
    final templates = _allRouterTemplates().toSet();
    final rows = {for (final row in _rows) row.template};
    expect(rows.difference(templates), isEmpty, reason: 'rows without a route');
    expect(
      templates.difference(rows),
      isEmpty,
      reason: 'routes without a row: add them to the viewer-by-path matrix',
    );
  });

  final viewers = <ClientViewer>[
    ClientViewer.guest,
    const ClientViewer.signedIn(),
    const ClientViewer.signedIn(phoneVerified: false),
    const ClientViewer.suspended(reason: 'Spam', appealCaseId: 'a-1'),
    const ClientViewer.banned(),
    ClientViewer.deletionPending(dueOn: DateTime(2026, 12, 24)),
    const ClientViewer.deleted(),
  ];

  for (final viewer in viewers) {
    group('${viewer.label} by path', () {
      for (final row in _rows) {
        testWidgets('${row.template} (${row.brq})', (tester) async {
          final app = await pumpClientApp(
            tester,
            app: const App(),
            registerApp: registerSessionObjects,
            viewer: viewer,
          );
          final outcome = _outcomeFor(row, viewer);
          if (outcome is NeedsArguments) return;
          final before = _requestCounts(app);
          await app.open(_concrete(row.template));
          await _expectOutcome(
            tester,
            app,
            outcome,
            before: before,
            reason: '${viewer.label} at ${row.template}',
          );
        });
      }
    });
  }

  group('what a restricted account may still open', () {
    test('only the appeal chain and the legal documents, by path', () {
      final open = _rows
          .where((row) => row.restricted != null)
          .map((row) => row.template)
          .toSet();
      expect(open, {
        ClientSafetyPaths.reportCase,
        ClientSafetyPaths.decision,
        ClientSafetyPaths.automatedDecision,
        ClientSafetyPaths.appeal,
        ClientPreferencesPaths.legalDocuments,
        ClientPreferencesPaths.legalDocument,
      });
    });
  });
}
