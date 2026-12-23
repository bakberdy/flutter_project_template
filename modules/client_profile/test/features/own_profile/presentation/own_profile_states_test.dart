// The own profile screen states: first load, offline, error with Retry, a
// refresh that fails, words and layout, in the Profile tab composition
// (`OwnProfileHost`).
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/account_header.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_skeleton.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/own_profile_host.dart';
import '../support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _owner,
  void Function(SampleAccountState account)? seed,
  void Function(FakeCallControl calls)? before,
  Size size = const Size(360, 1600),
  double textScale = 1,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  seed?.call(sl<SampleAccountState>());
  before?.call(FakeCallControl.instance);
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: size,
    textScale: textScale,
    wrap: (app) => ProfileEditorHost(child: app),
  );
}

Finder _retry() => find.widgetWithText(DsButton, _l10n.ownProfileRetry);

void main() {
  group('load states', () {
    testWidgets('the first load shows the skeleton and no profile', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) => calls.hold(SampleOwnProfileRemoteDataSource.getOp),
      );
      expect(find.byType(OwnProfileSkeleton), findsOneWidget);
      expect(find.byType(AccountHeader), findsNothing);
      FakeCallControl.instance.release(SampleOwnProfileRemoteDataSource.getOp);
      await settleClient(tester);
      expect(find.byType(AccountHeader), findsOneWidget);
      expect(find.byType(OwnProfileSkeleton), findsNothing);
    });

    testWidgets('offline shows the offline state with Retry and no profile', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleOwnProfileRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileOfflineTitle), findsOneWidget);
      expect(_retry(), findsOneWidget);
      expect(find.byType(AccountHeader), findsNothing);
    });

    testWidgets('a server error shows the error state with Retry', (
      tester,
    ) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNext(SampleOwnProfileRemoteDataSource.getOp),
      );
      expect(find.text(_l10n.ownProfileErrorTitle), findsOneWidget);
      expect(_retry(), findsOneWidget);
    });

    testWidgets('pull to refresh that fails keeps the profile on screen', (
      tester,
    ) async {
      await _pump(tester);
      FakeCallControl.instance.failNext(SampleOwnProfileRemoteDataSource.getOp);
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 500),
        1000,
      );
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(SampleOwnProfileRemoteDataSource.getOp),
        2,
      );
      expect(find.byType(AccountHeader), findsOneWidget);
      expect(find.byType(DsAnswerPage), findsNothing);
      expect(findSnackbar(), findsOneWidget);
    });

    testWidgets('pull to refresh that succeeds shows the new values', (
      tester,
    ) async {
      await _pump(tester);
      sl<SampleAccountState>().displayName = 'Dana Ospan';
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 500),
        1000,
      );
      await settleClient(tester);
      expect(find.text('Dana Ospan'), findsOneWidget);
    });
  });

  group('loading shows on the Retry button alone', () {
    testWidgets('a retry that succeeds', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleOwnProfileRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry(),
        operation: SampleOwnProfileRemoteDataSource.getOp,
      );
      expect(find.byType(AccountHeader), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      await _pump(
        tester,
        before: (calls) =>
            calls.failNextOffline(SampleOwnProfileRemoteDataSource.getOp),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: _retry(),
        operation: SampleOwnProfileRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(AccountHeader), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('own profile, long name', (
      tester,
      layout,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _owner);
      addTearDown(env.dispose);
      sl<SampleAccountState>().displayName =
          'Aliya-Gulnara Zhaksylykova-Bekmuratkyzy';
      await layout.pump(
        tester,
        routes: [ownProfileHostRoute],
        path: OwnProfileTestPaths.host,
        wrap: (app) => ProfileEditorHost(child: app),
      );
      expect(find.byType(AccountHeader), findsOneWidget);
    });
  });
}
