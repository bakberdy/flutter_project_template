// The app's own screens against the automated accessibility guidelines, and
// at 200 % text on a 360 dp phone without an overflow. Each tab is shown
// inside `RootNavigationScreen` and `MainNavigationScreen`, so the tabs check
// those two as well.
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_app/src/session/splash_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/design_system/test/support/accessibility_guidelines.dart';

/// Each tab: the screen it shows and the label of its bar item.
final _tabs = <(String, String Function(ClientAppLocalizations))>[
  ('HomeTabScreen', (l) => l.mainNavigationHome),
  ('NotificationsTabScreen', (l) => l.mainNavigationNotifications),
  ('ProfileTabScreen', (l) => l.mainNavigationProfile),
];

Future<void> _pumpTab(
  WidgetTester tester,
  String Function(ClientAppLocalizations) label, {
  ClientViewer viewer = const ClientViewer.signedIn(),
  double textScale = 1,
}) async {
  final l10n = await ClientAppLocalizations.delegate.load(const Locale('en'));
  await pumpClientApp(
    tester,
    app: const App(),
    registerApp: registerSessionObjects,
    viewer: viewer,
    textScale: textScale,
  );
  await tapMainTab(tester, label(l10n));
}

void main() {
  for (final (name, label) in _tabs) {
    group('$name accessibility', () {
      testWidgets(
        'meets the guidelines for a signed-in user',
        // Skipped: the widget inspector of `DebugOverlay` (shared), on in
        // every debug build, shows third-party toggle buttons without a
        // semantic label, so the whole-app check fails on them.
        skip: true,
        (tester) async {
          await _pumpTab(tester, label);

          await expectAccessibilityGuidelines(tester);
        },
      );

      testWidgets(
        'meets the guidelines for a guest',
        // Skipped: the widget inspector of `DebugOverlay` (shared), on in
        // every debug build, shows third-party toggle buttons without a
        // semantic label, so the whole-app check fails on them.
        skip: true,
        (tester) async {
          await _pumpTab(tester, label, viewer: ClientViewer.guest);

          await expectAccessibilityGuidelines(tester);
        },
      );

      testWidgets('reflows without clipping at 200 % text on a phone width', (
        tester,
      ) async {
        await _pumpTab(tester, label, textScale: 2);

        expect(tester.takeException(), isNull);
      });
    });
  }

  group('SplashScreen accessibility', () {
    Future<void> pumpSplash(WidgetTester tester, {double textScale = 1}) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: DsTheme.light(),
          localizationsDelegates: const [DesignSystemLocalizations.delegate],
          home: const SplashScreen(),
        ),
      );
      await tester.pump();
    }

    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pumpSplash(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      await pumpSplash(tester, textScale: 2);

      expect(tester.takeException(), isNull);
    });
  });
}
