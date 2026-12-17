// The appearance screen (spec-102-5, row "Appearance"): the theme is a device
// setting (decision D3: the contract has no theme), so nothing is sent.
import 'package:client_preferences/client_preferences.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

Finder _row(String title) => find.widgetWithText(DsSettingsRow, title).first;

bool _selected(WidgetTester tester, Finder row) =>
    tester.widget<DsSettingsRow>(row).selected;

Future<String?> _stored() => sl<UserPreferencesLocalDataSource>()
    .getUserPreference(key: ClientPreferencesConstants.themeModeStorageKey);

void main() {
  for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
    testWidgets('three choices: system, light, dark (${locale.languageCode})', (
      tester,
    ) async {
      await pumpPreferences(
        tester,
        _member,
        path: appearancePath,
        locale: locale,
      );
      await startTheme(tester);
      final l10n = await loadPreferencesL10n(locale);
      expect(find.byType(DsSettingsRow), findsNWidgets(3));
      expect(_row(l10n.themeSystem), findsOneWidget);
      expect(_row(l10n.themeLight), findsOneWidget);
      expect(_row(l10n.themeDark), findsOneWidget);
    });
  }

  testWidgets('the system theme is the choice until the user makes one', (
    tester,
  ) async {
    await pumpPreferences(tester, _member, path: appearancePath);
    await startTheme(tester);
    final l10n = await loadPreferencesL10n(const Locale('en'));
    expect(_selected(tester, _row(l10n.themeSystem)), isTrue);
    expect(_selected(tester, _row(l10n.themeLight)), isFalse);
    expect(_selected(tester, _row(l10n.themeDark)), isFalse);
  });

  for (final (title, theme)
      in <
        (
          String Function(ClientPreferencesLocalizations),
          UserTheme,
        )
      >[
        ((l) => l.themeDark, UserTheme.dark),
        ((l) => l.themeLight, UserTheme.light),
      ]) {
    testWidgets('${theme.name} applies at once, is kept and sends nothing', (
      tester,
    ) async {
      await pumpPreferences(tester, _member, path: appearancePath);
      await startTheme(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(title(l10n)));
      await settleClient(tester);
      final bloc = themeBlocOf(tester);
      expect(bloc.state.themeMode, theme);
      expect(bloc.state.appliedThemeMode, theme);
      expect(_selected(tester, _row(title(l10n))), isTrue);
      expect(_selected(tester, _row(l10n.themeSystem)), isFalse);
      expect(await _stored(), theme.name);
      final calls = FakeCallControl.instance;
      expect(calls.calls(FakeSettingsRemoteDataSource.updateSettingsOp), 0);
      expect(calls.calls(FakeSettingsRemoteDataSource.recordConsentOp), 0);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('a theme stored on the device is the one marked at start', (
    tester,
  ) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    await sl<UserPreferencesLocalDataSource>().setUserPreference(
      key: ClientPreferencesConstants.themeModeStorageKey,
      value: UserTheme.dark.name,
    );
    await pumpClientRoutes(
      tester,
      routes: preferencesTestRoutes,
      path: appearancePath,
    );
    await startTheme(tester);
    final l10n = await loadPreferencesL10n(const Locale('en'));
    expect(_selected(tester, _row(l10n.themeDark)), isTrue);
  });

  testClientLayouts('the appearance screen', (tester, layout) async {
    final env = await ClientFakeEnvironment.create(viewer: _member);
    addTearDown(env.dispose);
    await layout.pump(
      tester,
      routes: preferencesTestRoutes,
      path: appearancePath,
    );
    expect(find.byType(DsSettingsRow), findsNWidgets(3));
  });
}
