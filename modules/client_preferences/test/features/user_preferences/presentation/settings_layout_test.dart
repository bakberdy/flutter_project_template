// No overflow or other Flutter exception on Settings on the narrow phone and
// at large text, in en, ru and kk, with the longest texts the screen has.
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

void main() {
  testClientLayouts('settings with the marketing reset explanation', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    sl<FakeSettingsRemoteDataSource>().seed(
      location: true,
      marketingResetForTextChange: true,
      feedPersonalized: false,
    );
    await layout.pump(
      tester,
      routes: preferencesTestRoutes,
      path: settingsPath,
    );
    expect(find.byType(DsSettingsRow), findsWidgets);
  });

  testClientLayouts('settings load failure with Retry', (tester, layout) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    FakeCallControl.instance.failNextOffline(
      FakeSettingsRemoteDataSource.getSettingsOp,
    );
    await layout.pump(
      tester,
      routes: preferencesTestRoutes,
      path: settingsPath,
    );
    expect(find.byType(DsAnswerPage), findsOneWidget);
  });

  testClientLayouts('settings for a guest', (tester, layout) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    await layout.pump(
      tester,
      routes: preferencesTestRoutes,
      path: settingsPath,
    );
    expect(find.byType(DsAnswerPage), findsOneWidget);
  });
}
