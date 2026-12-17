// A language changed in Settings (BRQ-14 S1, AC2, R3) in the real app: every
// list of the tabs that holds texts the server translates loads again without
// a restart, and only once the language is stored, because `Accept-Language`
// is read from the storage.
import 'dart:async';

import 'package:client_app/app/app.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/gen/l10n/client_app_localizations.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// What each tab loads with server texts, and the requests it makes.
const _feed = [
  FakeFeedRemoteDataSource.listOp,
  FakePopularPlacesRemoteDataSource.listOp,
  FakeCatalogRemoteDataSource.citiesOp,
  FakeCatalogRemoteDataSource.categoriesOp,
];
const _otherTabs = [
  FakePlansRemoteDataSource.listOp,
  FakeSavedEventsRemoteDataSource.listOp,
  FakeNotificationRemoteDataSource.listOp,
  FakeOwnProfileRemoteDataSource.getOp,
];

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

  /// The `Accept-Language` of every request from now on, by operation.
  Map<String, List<String>> recordLanguages() {
    final asked = <String, List<String>>{};
    FakeCallControl.instance.onCall = (operation) => unawaited(
      sl<AcceptLanguageHeadersProvider>().headers().then(
        (headers) => asked
            .putIfAbsent(operation, () => [])
            .add(headers['Accept-Language'] as String),
      ),
    );
    return asked;
  }

  testWidgets('every loaded list asks again in the new language, and the Feed '
      'shows it', (tester) async {
    final en = await l10nOf('en');
    final preferences = await ClientPreferencesLocalizations.delegate.load(
      const Locale('en'),
    );
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
      viewer: const ClientViewer.signedIn(),
    );
    expect(find.text('Sport'), findsWidgets);
    // Every tab is opened, so its lists are loaded and stay alive.
    await tapMainTab(tester, en.mainNavigationMyEvents);
    await tapMainTab(tester, en.mainNavigationNotifications);
    await tapMainTab(tester, en.mainNavigationProfile);
    await openLanguages(tester);

    var asked = recordLanguages();
    await chooseLanguage(tester, preferences.languageRussianNative);
    for (final operation in [..._feed, ..._otherTabs]) {
      expect(asked[operation]?.toSet(), {'ru'}, reason: operation);
    }

    asked = recordLanguages();
    await chooseLanguage(tester, preferences.languageKazakhNative);
    for (final operation in [..._feed, ..._otherTabs]) {
      expect(asked[operation]?.toSet(), {'kk'}, reason: operation);
    }

    await tester.binding.handlePopRoute();
    await settleApp(tester);
    await tester.binding.handlePopRoute();
    await settleApp(tester);
    await tapMainTab(tester, (await l10nOf('kk')).mainNavigationFeed);
    expect(find.text('Спорт'), findsWidgets);
    expect(find.text('Үстел ойындары'), findsWidgets);
    expect(find.text('Sport'), findsNothing);
    expect(find.text('Board games'), findsNothing);
  });

  testWidgets('nothing loads again while the language is being stored', (
    tester,
  ) async {
    final en = await l10nOf('en');
    final preferences = await ClientPreferencesLocalizations.delegate.load(
      const Locale('en'),
    );
    await pumpClientApp(
      tester,
      app: const App(),
      registerApp: registerSessionObjects,
      viewer: const ClientViewer.signedIn(),
      seed: (_) async => sl<FakeSystemAppLanguageDataSource>().supported = true,
    );
    await tapMainTab(tester, en.mainNavigationProfile);
    await openLanguages(tester);

    final asked = recordLanguages();
    FakeCallControl.instance.hold(FakeSystemAppLanguageDataSource.writeOp);
    await chooseLanguage(tester, preferences.languageRussianNative);
    for (final operation in _feed) {
      expect(asked[operation], isNull, reason: operation);
    }

    FakeCallControl.instance.release(FakeSystemAppLanguageDataSource.writeOp);
    await settleApp(tester);
    for (final operation in _feed) {
      expect(asked[operation]?.toSet(), {'ru'}, reason: operation);
    }
  });
}
