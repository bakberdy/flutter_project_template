// The language screen (BRQ-02 S4.1, R11; BRQ-14 S1, AC1, AC2, R1; spec-102-5):
// system default first, then Kazakh, Russian and English; a choice applies at
// once, is kept on the device and sent to the server; no content is
// translated here.
import 'package:client_preferences/client_preferences.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/features/user_preferences/data/api/settings_api.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/screens/user_preferences_locale_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/preferences_ui_support.dart';

const _member = ClientViewer.signedIn();

Finder _row(String title) => find.widgetWithText(DsSettingsRow, title).first;

bool _selected(WidgetTester tester, Finder row) =>
    tester.widget<DsSettingsRow>(row).selected;

Future<String?> _stored() => sl<UserPreferencesLocalDataSource>()
    .getUserPreference(key: ClientPreferencesConstants.localeStorageKey);

FakeSettingsRemoteDataSource get _server => sl<FakeSettingsRemoteDataSource>();

/// The three languages, the title each shows (native name), its code and the
/// value the server stores.
final _languages =
    <
      (
        String Function(ClientPreferencesLocalizations),
        String,
        UserInterfaceLanguage,
      )
    >[
      ((l) => l.languageKazakhNative, 'kk', UserInterfaceLanguage.kk),
      ((l) => l.languageRussianNative, 'ru', UserInterfaceLanguage.ru),
      ((l) => l.languageEnglishNative, 'en', UserInterfaceLanguage.en),
    ];

void main() {
  group('what the screen shows', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets(
        'system default and the three languages, in ${locale.languageCode}',
        (
          tester,
        ) async {
          await pumpPreferences(
            tester,
            _member,
            path: localePath,
            locale: locale,
          );
          await startLocale(tester);
          final l10n = await loadPreferencesL10n(locale);
          expect(find.byType(DsSettingsRow), findsNWidgets(4));
          expect(_row(l10n.languageSystemDefault), findsOneWidget);
          // Each language is named in its own language, with the name in the
          // interface language under it.
          expect(_row(l10n.languageKazakhNative), findsOneWidget);
          expect(_row(l10n.languageRussianNative), findsOneWidget);
          expect(_row(l10n.languageEnglishNative), findsOneWidget);
          expect(find.text(l10n.languageKazakh), findsWidgets);
          expect(find.text(l10n.languageRussian), findsWidgets);
          expect(find.text(l10n.languageEnglish), findsWidgets);
        },
      );
    }

    testWidgets('system default is the choice until the user makes one (R11)', (
      tester,
    ) async {
      await pumpPreferences(tester, _member, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(_selected(tester, _row(l10n.languageSystemDefault)), isTrue);
      for (final (title, _, _) in _languages) {
        expect(_selected(tester, _row(title(l10n))), isFalse);
      }
      expect(localeBlocOf(tester).state.languageCode, isNull);
    });

    testWidgets('a language stored on the device is the one marked', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await sl<UserPreferencesLocalDataSource>().setUserPreference(
        key: ClientPreferencesConstants.localeStorageKey,
        value: 'kk',
      );
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: localePath,
      );
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(_selected(tester, _row(l10n.languageKazakhNative)), isTrue);
      expect(_selected(tester, _row(l10n.languageSystemDefault)), isFalse);
    });

    testWidgets('the marked row cannot be tapped again', (tester) async {
      await pumpPreferences(tester, _member, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(
        tester.widget<DsSettingsRow>(_row(l10n.languageSystemDefault)).onTap,
        isNull,
      );
    });
  });

  group('choosing a language', () {
    for (final (title, code, serverValue) in _languages) {
      testWidgets('$code applies at once, is kept and is sent', (tester) async {
        await pumpPreferences(tester, _member, path: localePath);
        await startLocale(tester);
        final l10n = await loadPreferencesL10n(const Locale('en'));
        await tester.tap(_row(title(l10n)));
        await settleClient(tester);
        // Applied: the bloc the app reads for its locale.
        expect(localeBlocOf(tester).state.languageCode, code);
        expect(_selected(tester, _row(title(l10n))), isTrue);
        expect(_selected(tester, _row(l10n.languageSystemDefault)), isFalse);
        // Kept on the device.
        expect(await _stored(), code);
        // Sent to the account (BRQ-02 S4.1).
        expect(_server.interfaceLanguage, serverValue);
        expect(_server.settingsUpdates.last.interfaceLanguage, serverValue);
        // Nothing else changed on the server.
        expect(_server.settingsUpdates.last.feedMode, isNull);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('the choice survives a restart of the app', (tester) async {
      await pumpPreferences(tester, _member, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.languageRussianNative));
      await settleClient(tester);
      // A new bloc, as after a restart, reads what was kept.
      final restarted = sl<LocaleBloc>();
      addTearDown(restarted.close);
      restarted.add(
        const LocaleEvent.started(deviceLanguageCode: 'en'),
      );
      await settleClient(tester);
      expect(restarted.state.languageCode, 'ru');
    });

    testWidgets('"System default" removes the choice and tells the server', (
      tester,
    ) async {
      await pumpPreferences(tester, _member, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.languageKazakhNative));
      await settleClient(tester);
      await tester.tap(_row(l10n.languageSystemDefault));
      await settleClient(tester);
      expect(localeBlocOf(tester).state.languageCode, isNull);
      expect(await _stored(), isNull);
      expect(_server.interfaceLanguage, UserInterfaceLanguage.system);
      expect(_selected(tester, _row(l10n.languageSystemDefault)), isTrue);
    });

    testWidgets('no connection: the choice stays on the device, no error', (
      tester,
    ) async {
      await pumpPreferences(tester, _member, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      FakeCallControl.instance.failNextOffline(
        FakeSettingsRemoteDataSource.updateSettingsOp,
      );
      await tester.tap(_row(l10n.languageEnglishNative));
      await settleClient(tester);
      expect(localeBlocOf(tester).state.languageCode, 'en');
      expect(await _stored(), 'en');
      expect(_selected(tester, _row(l10n.languageEnglishNative)), isTrue);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(DsAlert), findsNothing);
    });

    testWidgets('a guest keeps the choice on the device', (tester) async {
      await pumpPreferences(tester, ClientViewer.guest, path: localePath);
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.languageKazakhNative));
      await settleClient(tester);
      expect(localeBlocOf(tester).state.languageCode, 'kk');
      expect(await _stored(), 'kk');
      // The server holds nothing for a guest.
      expect(_server.interfaceLanguage, UserInterfaceLanguage.system);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('the operating system keeps a per-app language', () {
    testWidgets('a choice is written to the system settings too', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeSystemAppLanguageDataSource>().supported = true;
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: localePath,
      );
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      await tester.tap(_row(l10n.languageRussianNative));
      await settleClient(tester);
      expect(sl<FakeSystemAppLanguageDataSource>().systemLanguage, 'ru');
      expect(localeBlocOf(tester).state.languageCode, 'ru');
    });

    testWidgets('a language chosen in the system settings wins at start', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeSystemAppLanguageDataSource>()
        ..supported = true
        ..systemLanguage = 'kk';
      await pumpClientRoutes(
        tester,
        routes: preferencesTestRoutes,
        path: localePath,
      );
      await startLocale(tester);
      final l10n = await loadPreferencesL10n(const Locale('en'));
      expect(_selected(tester, _row(l10n.languageKazakhNative)), isTrue);
      expect(await _stored(), 'kk');
    });

    for (final failWith in <({int statusCode, String errorCode})?>[
      null,
      acceptedFailure,
    ]) {
      testWidgets(
        'the tapped row alone loads while the system write runs: '
        'a write that ${failWith == null ? 'succeeds' : 'fails'}',
        (tester) async {
          final env = await ClientFakeEnvironment.create(viewer: _member);
          addTearDown(env.dispose);
          sl<FakeSystemAppLanguageDataSource>().supported = true;
          await pumpClientRoutes(
            tester,
            routes: preferencesTestRoutes,
            path: localePath,
          );
          await startLocale(tester);
          final l10n = await loadPreferencesL10n(const Locale('en'));
          await expectActionLoadsOnItsButton(
            tester,
            button: _row(l10n.languageRussianNative),
            operation: FakeSystemAppLanguageDataSource.writeOp,
            failWith: failWith,
          );
        },
      );
    }
  });

  group('texts change at once', () {
    testWidgets('the screen itself switches language without a restart', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      final bloc = sl<LocaleBloc>();
      addTearDown(bloc.close);
      bloc.add(const LocaleEvent.started(deviceLanguageCode: 'en'));
      // The app (`app.dart`) builds its MaterialApp from this bloc.
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: BlocBuilder<LocaleBloc, LocaleState>(
            builder: (context, state) => MaterialApp(
              theme: DsTheme.light(),
              locale: switch (state.languageCode) {
                final String code => Locale(code),
                null => const Locale('en'),
              },
              localizationsDelegates: clientTestLocalizationsDelegates,
              supportedLocales: clientTestLocales,
              home: const UserPreferencesLocaleScreen(),
            ),
          ),
        ),
      );
      await settleClient(tester);
      final en = await loadPreferencesL10n(const Locale('en'));
      final ru = await loadPreferencesL10n(const Locale('ru'));
      final kk = await loadPreferencesL10n(const Locale('kk'));
      expect(find.text(en.languageTitle), findsOneWidget);
      expect(find.text(en.languageSystemDefault), findsOneWidget);

      await tester.tap(_row(ru.languageRussianNative));
      await settleClient(tester);
      expect(find.text(ru.languageTitle), findsOneWidget);
      expect(find.text(ru.languageSystemDefault), findsOneWidget);
      expect(find.text(en.languageTitle), findsNothing);

      await tester.tap(_row(kk.languageKazakhNative));
      await settleClient(tester);
      expect(find.text(kk.languageTitle), findsOneWidget);
      expect(find.text(kk.languageSystemDefault), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('the language screen', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await layout.pump(
        tester,
        routes: preferencesTestRoutes,
        path: localePath,
      );
      expect(find.byType(DsSettingsRow), findsNWidgets(4));
    });
  });
}
