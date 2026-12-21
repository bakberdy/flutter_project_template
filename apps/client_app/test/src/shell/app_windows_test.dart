// The whole app in the windows besides a phone in portrait: the main
// navigation is a rail in a phone in landscape and on a tablet, every tab
// lays out without an overflow, and a rotation keeps the open tab.
import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_mobile.dart';

Future<ClientAppLocalizations> _l10n() =>
    ClientAppLocalizations.delegate.load(const Locale('en'));

Future<ClientAppHandle> _pump(
  WidgetTester tester,
  Size size, {
  ClientViewer viewer = const ClientViewer.signedIn(),
}) => pumpClientApp(
  tester,
  app: const App(),
  registerApp: registerSessionObjects,
  viewer: viewer,
  size: size,
);

void main() {
  for (final layout in clientWindowLayouts) {
    final rail = DsWindowSize.of(layout.size).usesNavigationRail;
    testWidgets('${rail ? 'a rail' : 'the bottom bar'} and every tab lay out '
        '[${layout.name}]', (tester) async {
      final l10n = await _l10n();
      await _pump(tester, layout.size);

      expect(
        find.byType(DsNavigationRail),
        rail ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(BottomNavigation),
        rail ? findsNothing : findsOneWidget,
      );
      for (final label in [
        l10n.mainNavigationNotifications,
        l10n.mainNavigationProfile,
        l10n.mainNavigationHome,
      ]) {
        await tapMainTab(tester, label);
        expect(tester.takeException(), isNull, reason: label);
        expect(
          tester.widget<DsNavigationItem>(mainTabItem(label)).selected,
          isTrue,
          reason: label,
        );
      }
    });
  }

  testWidgets('a guest gets the rail on a tablet too', (tester) async {
    await _pump(tester, clientTabletSize, viewer: ClientViewer.guest);

    expect(find.byType(DsNavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('turning the phone keeps the open tab', (tester) async {
    final l10n = await _l10n();
    final app = await _pump(tester, clientPhoneSize);
    await tapMainTab(tester, l10n.mainNavigationProfile);

    tester.view.physicalSize = clientPhoneLandscapeSize * 3;
    await app.settle();

    expect(find.byType(DsNavigationRail), findsOneWidget);
    expect(
      tester
          .widget<DsNavigationItem>(mainTabItem(l10n.mainNavigationProfile))
          .selected,
      isTrue,
    );
    expect(app.shows('ProfileTabRoute'), isTrue);
  });
}
