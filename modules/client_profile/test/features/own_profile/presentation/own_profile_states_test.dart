// The own profile screen states (BRQ-02 S1, S3, AC1): first load, offline,
// error with Retry, a refresh that fails, the guest, the entries to Edit,
// Settings and Appeal, words and layout, in the Profile tab composition
// (`OwnProfileHost`).
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_skeleton.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/own_profile_host.dart';
import '../support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _owner,
  void Function(FakeProfileServer server)? seed,
  void Function(FakeCallControl calls)? before,
  Size size = const Size(360, 1600),
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  (seed ?? (server) => server.seedOwn(reputation: const FakeReputation()))(
    sl<FakeProfileServer>(),
  );
  before?.call(FakeCallControl.instance);
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute, profileEditorHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

Finder _retry() => find.widgetWithText(DsButton, _l10n.ownProfileRetry);

void main() {
  group('who opens the own profile', () {
    testWidgets('a guest gets no profile field: the 401 is an error state', (
      tester,
    ) async {
      await _pump(tester, viewer: ClientViewer.guest);
      // The Profile tab shows the registration wall to a guest before this
      // screen exists (apps/client_app); the module itself must still never
      // show a profile without a session.
      expect(find.byType(ProfileHeader), findsNothing);
      expect(find.byType(ReliabilityCard), findsNothing);
      expect(find.byType(DsAnswerPage), findsOneWidget);
    });
  });

  group('entries on the profile', () {
    testWidgets('Edit opens the profile editor', (tester) async {
      await _pump(tester);
      await tester.tap(find.widgetWithText(DsButton, _l10n.ownProfileEdit));
      await settleClient(tester);
      expect(find.text(_l10n.profileEditTitle), findsOneWidget);
    });

    testWidgets('Settings is an icon button of the header', (tester) async {
      final shell = await _pump(tester);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is DsIconButton && widget.icon == DsIcons.settings,
        ),
      );
      await settleClient(tester);
      expect(shell.pushedPaths, [OwnProfileTestPaths.settings]);
    });

    testWidgets('Appeal opens the appeal of the automated decision', (
      tester,
    ) async {
      final shell = await _pump(
        tester,
        seed: (server) => server.seedOwn(
          reliabilityPercent: 40,
          confirmationsCounted: 6,
          restriction: FakeRestriction(since: DateTime.utc(2026, 11, 3)),
        ),
      );
      await tester.tap(
        find.widgetWithText(DsButton, _l10n.ownReliabilityAppeal),
      );
      await settleClient(tester);
      expect(shell.pushedPaths, hasLength(1));
      expect(shell.pushedPaths.single, contains('decision-1'));
    });
  });

  group('load states', () {
    testWidgets('the first load shows the skeleton and no profile', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) => calls.hold(FakeOwnProfileRemoteDataSource.getOp),
      );
      expect(find.byType(OwnProfileSkeleton), findsOneWidget);
      expect(find.byType(ProfileHeader), findsNothing);
      expect(find.byType(ReliabilityCard), findsNothing);
      FakeCallControl.instance.release(FakeOwnProfileRemoteDataSource.getOp);
      await settleClient(tester);
      expect(find.byType(ProfileHeader), findsOneWidget);
      expect(find.byType(OwnProfileSkeleton), findsNothing);
    });

    testWidgets('offline shows the offline state with Retry and no profile', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeOwnProfileRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileOfflineTitle), findsOneWidget);
      expect(_retry(), findsOneWidget);
      expect(find.byType(ProfileHeader), findsNothing);
    });

    testWidgets('a server error shows the error state with Retry', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) => calls.failNext(FakeOwnProfileRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileErrorTitle), findsOneWidget);
      expect(_retry(), findsOneWidget);
      expect(find.byType(ReliabilityCard), findsNothing);
    });

    testWidgets('pull to refresh that fails keeps the profile on screen', (
      tester,
    ) async {
      await _pump(tester);
      FakeCallControl.instance.failNext(FakeOwnProfileRemoteDataSource.getOp);
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 500),
        1000,
      );
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeOwnProfileRemoteDataSource.getOp),
        2,
      );
      expect(find.byType(ProfileHeader), findsOneWidget);
      expect(find.byType(DsAnswerPage), findsNothing);
      expect(findSnackbar(), findsOneWidget);
    });

    testWidgets('pull to refresh that succeeds shows the new values', (
      tester,
    ) async {
      await _pump(tester);
      sl<FakeProfileServer>().own.eventsAttended = 11;
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 500),
        1000,
      );
      await settleClient(tester);
      expect(find.text('11'), findsOneWidget);
    });
  });

  group('loading shows on the Retry button alone', () {
    testWidgets('a retry that succeeds', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeOwnProfileRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry(),
        operation: FakeOwnProfileRemoteDataSource.getOp,
      );
      expect(find.byType(ProfileHeader), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(FakeOwnProfileRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry(),
        operation: FakeOwnProfileRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(ProfileHeader), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('own profile, restricted, long texts', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _owner);
      addTearDown(env.dispose);
      sl<FakeProfileServer>().seedOwn(
        displayName: 'Aliya-Gulnara Zhaksylykova-Bekmuratkyzy',
        interestIds: [
          for (final category
              in sl<FakeCatalogRemoteDataSource>().seededCategories)
            category.id,
        ],
        languages: const ['ru', 'kk', 'en', 'other'],
        reputation: const FakeReputation(forceMajeureCancellations90d: 2),
        isCommercial: true,
        commercialSetBy: 'moderator',
        reliabilityPercent: 40,
        confirmationsCounted: 6,
        restriction: FakeRestriction(
          since: DateTime.utc(2026, 11, 3),
          reason:
              'The reliability of 40 % is below the 50 % threshold after six '
              'confirmed events, so Open events behave as Approval events '
              'for you until it recovers.',
          appealStatus: 'under_review',
        ),
      );
      await layout.pump(
        tester,
        routes: [ownProfileHostRoute, profileEditorHostRoute],
        path: OwnProfileTestPaths.host,
      );
      expect(find.byType(ProfileHeader), findsOneWidget);
    });
  });
}
