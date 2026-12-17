import 'dart:async';

import 'package:client_preferences/gen/l10n/client_preferences_localizations.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/settings/settings_bloc.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/widgets/settings_content.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../support/settings_fixtures.dart';

class _MockBloc extends Mock implements SettingsBloc {}

void main() {
  late _MockBloc bloc;
  late int languageTaps;
  late int deleteTaps;
  late int downloadTaps;
  late int withdrawTaps;

  setUpAll(() {
    registerFallbackValue(const SettingsEvent.started());
  });

  setUp(() {
    bloc = _MockBloc();
    languageTaps = 0;
    deleteTaps = 0;
    downloadTaps = 0;
    withdrawTaps = 0;
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    SettingsState state, {
    String locale = 'en',
  }) async {
    when(() => bloc.state).thenReturn(state);
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientPreferencesLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientPreferencesLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<SettingsBloc>.value(
            value: bloc,
            child: SettingsContent(
              languageName: 'System default',
              onLanguageTap: () => languageTaps++,
              onAppearanceTap: () {},
              onNotificationsTap: () {},
              onDownloadData: () => downloadTaps++,
              onDeleteAccount: () => deleteTaps++,
              onWithdrawPersonalData: () => withdrawTaps++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  const loaded = SettingsState(
    loadStatus: StateStatus.success(),
    data: settingsData,
  );

  testWidgets('shows both consents as checkboxes, never switches (R6)', (
    tester,
  ) async {
    await pump(tester, loaded);

    expect(find.byType(DsCheckbox), findsNWidgets(3));
    expect(find.text('Precise location'), findsOneWidget);
    expect(find.text('Marketing messages'), findsOneWidget);
    expect(
      find.text('Offers and news from the app, at most 2 a week.'),
      findsOneWidget,
    );
    // The only switch is the feed mode; no analytics consent exists.
    expect(find.textContaining('nalytics'), findsNothing);
    final boxes = tester
        .widgetList<DsCheckbox>(find.byType(DsCheckbox))
        .map((box) => box.selection)
        .toList();
    expect(boxes, [
      DsCheckboxSelection.checked, // C1, given at registration
      DsCheckboxSelection.unchecked, // C2
      DsCheckboxSelection.checked, // C5
    ]);
  });

  testWidgets('a tap on a checkbox asks to record that consent', (
    tester,
  ) async {
    await pump(tester, loaded);

    await tester.tap(find.text('Precise location'));
    await tester.pump();
    await tester.tap(find.text('Marketing messages'));
    await tester.pump();

    final events = verify(() => bloc.add(captureAny())).captured;
    expect(events, [
      const SettingsEvent.consentChanged(
        kind: ConsentKind.location,
        granted: true,
      ),
      const SettingsEvent.consentChanged(
        kind: ConsentKind.marketing,
        granted: false,
      ),
    ]);
  });

  testWidgets('unticking C1 asks to confirm the deletion (A7)', (tester) async {
    await pump(tester, loaded);

    await tester.tap(find.text('Personal data processing'));
    await tester.pump();

    expect(withdrawTaps, 1);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('Download my data opens the data export (S6)', (tester) async {
    await pump(tester, loaded);

    await tester.ensureVisible(find.text('Download my data'));
    await tester.tap(find.text('Download my data'));
    await tester.pump();

    expect(downloadTaps, 1);
  });

  testWidgets('Delete account opens the deletion flow', (tester) async {
    await pump(tester, loaded);

    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await tester.pump();

    expect(deleteTaps, 1);
  });

  testWidgets('the personalization switch turns the feed mode off', (
    tester,
  ) async {
    await pump(tester, loaded);

    await tester.tap(find.byType(DsSwitch));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const SettingsEvent.feedChanged(personalized: false),
    );
  });

  testWidgets('the language row shows the choice and opens the picker', (
    tester,
  ) async {
    await pump(tester, loaded);

    expect(find.text('System default'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await tester.pump();

    expect(languageTaps, 1);
  });

  testWidgets('a checkbox is inert while its change is saved', (tester) async {
    await pump(
      tester,
      loaded.copyWith(saving: {SettingsChange.location}),
    );

    await tester.tap(find.text('Precise location'));
    await tester.pump();

    verifyNever(() => bloc.add(any()));
  });

  testWidgets('offline shows the state with Retry', (tester) async {
    await pump(
      tester,
      const SettingsState(
        loadStatus: StateStatus.error(NoConnectionFailure(source: 't')),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const SettingsEvent.started(),
    );
  });

  testWidgets('a retry keeps the error on screen with Retry loading', (
    tester,
  ) async {
    await pump(
      tester,
      const SettingsState(
        loadStatus: StateStatus.loading(),
        loadFailure: NoConnectionFailure(source: 't'),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.primaryActionLoading, isTrue);
  });

  testWidgets('the texts exist in ru and kk without forbidden words', (
    tester,
  ) async {
    for (final locale in ['ru', 'kk']) {
      await pump(tester, loaded, locale: locale);
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? '')
          .join(' ')
          .toLowerCase();
      expect(shown, isNot(contains('провер')));
      expect(shown, isNot(contains('безопасн')));
      expect(shown, isNot(contains('analytics')));
      expect(shown, isNot(contains('settingsTitle')));
    }
  });
}
