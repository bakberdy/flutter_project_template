// Every screen of the module against the automated accessibility guidelines,
// at 200 % text on a 360 dp phone without an overflow, and in every window
// of `clientWindowLayouts` (landscape and tablets).
import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../design_system/test/support/accessibility_guidelines.dart';
import '../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

/// Each screen: its name, the viewer who opens it and its path.
final _screens = <(String, ClientViewer, String)>[
  ('SettingsScreen', _member, settingsPath),
  ('UserPreferencesAppearanceScreen', _member, appearancePath),
  ('UserPreferencesLocaleScreen', _member, localePath),
  (
    'LegalDocumentsScreen',
    ClientViewer.guest,
    ClientPreferencesPaths.legalDocuments,
  ),
  (
    'LegalDocumentScreen',
    ClientViewer.guest,
    ClientPreferencesPaths.legalDocumentOf(code: 'terms'),
  ),
];

void main() {
  for (final (name, viewer, path) in _screens) {
    group('$name accessibility', () {
      testWidgets('meets the tap-target, label and contrast guidelines', (
        tester,
      ) async {
        await pumpPreferences(
          tester,
          viewer,
          path: path,
          size: clientPhoneSize,
        );

        await expectAccessibilityGuidelines(tester);
      });

      testWidgets('reflows without clipping at 200 % text on a phone width', (
        tester,
      ) async {
        await pumpPreferences(
          tester,
          viewer,
          path: path,
          size: const Size(360, 800),
          textScale: 2,
        );

        expect(tester.takeException(), isNull);
      });

      for (final layout in clientWindowLayouts) {
        testWidgets('lays out without overflow [${layout.name}]', (
          tester,
        ) async {
          await pumpPreferences(tester, viewer, path: path, size: layout.size);

          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
