// A language changed in Settings in the real app: the app shows it without a
// restart, and the requests that follow carry it, only once the language is
// stored, because `Accept-Language` is read from the storage.

import 'package:client_app/app/app.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/register_app_objects.dart';

void main() {
  Future<ClientAppLocalizations> l10nOf(String code) =>
      ClientAppLocalizations.delegate.load(Locale(code));

  Future<void> openLanguages(WidgetTester tester) async {
    await tapVisible(tester, find.bySemanticsLabel('Settings').first);
    await settleApp(tester);
    await tapVisible(tester, find.text('Language'));
    await settleApp(tester);
  }

  Future<void> chooseLanguage(WidgetTester tester, String nativeName) async {
    await tester.tap(find.widgetWithText(DsSettingsRow, nativeName).first);
    await settleApp(tester);
  }

  testWidgets('the app shows the new language and the next requests carry '
      'it', (tester) async {
    final en = await l10nOf('en');
    final ru = await l10nOf('ru');
    final preferences = await ClientPreferencesLocalizations.delegate.load(
      const Locale('en'),
    );
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.signedIn(),
    );
    await tapMainTab(tester, en.mainNavigationProfile);
    await openLanguages(tester);

    await chooseLanguage(tester, preferences.languageRussianNative);
    expect(find.text(ru.mainNavigationNotifications), findsNothing);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(mainTabItem(ru.mainNavigationNotifications), findsOneWidget);
    await tapMainTab(tester, ru.mainNavigationNotifications);
    expect(find.text('Новый вход'), findsOneWidget);
  });

  testWidgets('the Language row names the choice, also when no text changes', (
    tester,
  ) async {
    final en = await l10nOf('en');
    final preferences = await ClientPreferencesLocalizations.delegate.load(
      const Locale('en'),
    );
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.signedIn(),
    );
    String? choice() => tester
        .widget<DsSettingsRow>(
          find.widgetWithText(
            DsSettingsRow,
            preferences.languageTitle,
            skipOffstage: false,
          ),
        )
        .value;
    await tapMainTab(tester, en.mainNavigationProfile);
    await openLanguages(tester);
    expect(choice(), preferences.languageSystemDefault);

    await chooseLanguage(tester, preferences.languageEnglishNative);
    await tester.binding.handlePopRoute();
    await settleApp(tester);

    expect(choice(), preferences.languageEnglishNative);
  });

  testWidgets('the app keeps the language until it is stored', (tester) async {
    final en = await l10nOf('en');
    final ru = await l10nOf('ru');
    final preferences = await ClientPreferencesLocalizations.delegate.load(
      const Locale('en'),
    );
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerAppObjects,
      viewer: const ClientViewer.signedIn(),
      seed: (_) async => sl<FakeSystemAppLanguageDataSource>().supported = true,
    );
    await tapMainTab(tester, en.mainNavigationProfile);
    await openLanguages(tester);

    FakeCallControl.instance.hold(FakeSystemAppLanguageDataSource.writeOp);
    await chooseLanguage(tester, preferences.languageRussianNative);
    expect(find.text('Language'), findsWidgets);

    FakeCallControl.instance.release(FakeSystemAppLanguageDataSource.writeOp);
    await settleApp(tester);
    expect(find.text('Language'), findsNothing);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    expect(mainTabItem(ru.mainNavigationProfile), findsOneWidget);
  });
}
