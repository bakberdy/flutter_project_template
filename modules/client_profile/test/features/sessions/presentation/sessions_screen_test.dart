import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart';
import 'package:client_profile/src/features/sessions/presentation/screens/sessions_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/session_fixtures.dart';

class _MockBloc extends Mock implements SessionsBloc {}

void main() {
  usePackageAssets();

  late _MockBloc bloc;
  late RecordingNavigationBloc navigation;

  setUpAll(() {
    registerFallbackValue(const SessionsEvent.started());
  });

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
    navigation = RecordingNavigationBloc();
  });

  tearDown(() => navigation.close());

  Future<void> pump(
    WidgetTester tester,
    SessionsState state, {
    String locale = 'en',
    Size size = const Size(600, 1600),
  }) async {
    when(() => bloc.state).thenReturn(state);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<NavigationBloc>.value(value: navigation),
            BlocProvider<SessionsBloc>.value(value: bloc),
          ],
          child: const SessionsScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  SessionsState loaded(List<DeviceSession> sessions) {
    final list = SessionList(sessions);
    return SessionsState(
      listStatus: const StateStatus.success(),
      listShown: true,
      sessions: list,
      revokeButtons: {
        for (final session in sessions) session.id: ButtonStatus.enabled,
      },
      revokeOthersButton: ButtonStatus.fromEnabled(
        enabled: list.canRevokeOthers,
      ),
    );
  }

  Finder revokeOthers() =>
      find.widgetWithText(DsListAction, 'Sign out all other devices');

  testWidgets('lists the devices and marks this one', (tester) async {
    await pump(tester, loaded([thisDevice, tablet, browser]));

    expect(find.text('Devices'), findsOneWidget);
    expect(find.text('iPhone 17 · iOS'), findsOneWidget);
    expect(find.textContaining('This device'), findsOneWidget);
    expect(find.text('Pixel Tablet · Android'), findsOneWidget);
    expect(find.text('Other device'), findsOneWidget);
    expect(find.text('No other devices'), findsNothing);
  });

  testWidgets('with no other device: empty state and the action is off', (
    tester,
  ) async {
    await pump(tester, loaded([thisDevice]));

    expect(find.text('No other devices'), findsOneWidget);
    expect(tester.widget<DsListAction>(revokeOthers()).onPressed, isNull);
  });

  testWidgets('Sign out all other devices asks first, then revokes', (
    tester,
  ) async {
    await pump(tester, loaded([thisDevice, tablet]));
    expect(tester.widget<DsListAction>(revokeOthers()).onPressed, isNotNull);

    await tester.tap(revokeOthers());
    await tester.pumpAndSettle();
    expect(find.text('Sign out all other devices?'), findsOneWidget);
    verifyNever(() => bloc.add(any()));
    await tester.tap(
      find.widgetWithText(DsButton, 'Sign out all other devices'),
    );
    await tester.pumpAndSettle();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const SessionsEvent.revokeOthersRequested(),
    );
  });

  testWidgets('asks the app for one log-out once this device is signed out', (
    tester,
  ) async {
    final states = StreamController<SessionsState>.broadcast();
    addTearDown(states.close);
    when(() => bloc.stream).thenAnswer((_) => states.stream);
    await pump(tester, loaded([thisDevice, tablet, browser]));

    states.add(loaded([thisDevice, browser]));
    await tester.pump();
    expect(navigation.sent, isEmpty, reason: 'another device was signed out');

    states.add(loaded([browser]).copyWith(signedOutThisDevice: true));
    await tester.pump();

    expect(navigation.sent, [isA<LoggedOutCommand>()]);
  });

  testWidgets('a screen reader offers End session on a device row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, loaded([thisDevice, tablet]));

    final row = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Pixel Tablet')),
    );
    expect(
      row,
      isSemantics(
        customActions: const [CustomSemanticsAction(label: 'End session')],
      ),
    );
    handle.dispose();
  });

  testWidgets('the action is disabled while a revoke runs', (tester) async {
    await pump(
      tester,
      loaded([thisDevice, tablet]).copyWith(
        revokeButtons: {
          thisDevice.id: ButtonStatus.disabled,
          tablet.id: ButtonStatus.disabled,
        },
        revokeOthersButton: ButtonStatus.disabled,
        confirmButton: ButtonStatus.loading,
      ),
    );

    expect(tester.widget<DsListAction>(revokeOthers()).onPressed, isNull);
  });

  testWidgets('offline shows the state with Retry', (tester) async {
    await pump(
      tester,
      const SessionsState(
        listStatus: StateStatus.error(NoConnectionFailure(source: 't')),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const SessionsEvent.retried(),
    );
  });

  testWidgets('a retry keeps the error on screen with Retry loading', (
    tester,
  ) async {
    await pump(
      tester,
      const SessionsState(
        listStatus: StateStatus.error(NoConnectionFailure(source: 't')),
        retryButton: ButtonStatus.loading,
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.primaryActionLoading, isTrue);
  });

  testWidgets('ru and kk show the texts', (tester) async {
    for (final (locale, title) in [
      ('ru', 'Устройства'),
      ('kk', 'Құрылғылар'),
    ]) {
      await pump(tester, loaded([thisDevice]), locale: locale);
      expect(find.text(title), findsOneWidget);
    }
  });

  group('accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester, loaded([thisDevice, tablet, browser]));

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(
        tester,
        loaded([thisDevice, tablet, browser]),
        size: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
