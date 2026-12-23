import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/presentation/blocs/delete_account/delete_account_bloc.dart';
import 'package:client_profile/src/features/delete_account/presentation/screens/delete_account_screen.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/deletion_fixtures.dart';

class _MockBloc extends Mock implements DeleteAccountBloc {}

void main() {
  usePackageAssets();

  late _MockBloc bloc;
  late StreamController<DeleteAccountState> states;
  late RecordingNavigationBloc handler;

  setUpAll(() {
    registerFallbackValue(const DeleteAccountEvent.started());
  });

  setUp(() {
    bloc = _MockBloc();
    states = StreamController<DeleteAccountState>.broadcast();
    handler = RecordingNavigationBloc();
    when(() => bloc.stream).thenAnswer((_) => states.stream);
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
  });

  tearDown(() async {
    await states.close();
    await handler.close();
  });

  Future<void> pump(
    WidgetTester tester,
    DeleteAccountState state, {
    String locale = 'en',
    Size size = const Size(600, 1800),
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
        home: BlocProvider<NavigationBloc>.value(
          value: handler,
          child: BlocProvider<DeleteAccountBloc>.value(
            value: bloc,
            child: const DeleteAccountScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  const loaded = DeleteAccountState(
    reason: DeletionReason.userRequest,
    status: StateStatus.success(),
    deleteButton: ButtonStatus.enabled,
    preview: preview,
  );

  testWidgets('shows what will happen before anything is deleted', (
    tester,
  ) async {
    await pump(tester, loaded);

    expect(find.textContaining('erased within 14 days'), findsOneWidget);
    expect(find.textContaining('device list are deleted'), findsOneWidget);
    expect(find.text('Delete account'), findsWidgets);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('the Dialog asks first; nothing is sent until it is confirmed', (
    tester,
  ) async {
    await pump(tester, loaded);

    await tester.tap(find.widgetWithText(DsButton, 'Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('This cannot be undone.'), findsOneWidget);
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.widgetWithText(DsButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DsButton, 'Delete account').last);
    await tester.pumpAndSettle();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DeleteAccountEvent.confirmed(),
    );
  });

  testWidgets('a requested deletion tells the app once, with the date', (
    tester,
  ) async {
    await pump(tester, loaded);

    final requesting = loaded.copyWith(deleteButton: ButtonStatus.loading);
    states.add(requesting);
    await tester.pump();
    final done = loaded.copyWith(
      requested: requested,
      deleteButton: ButtonStatus.disabled,
    );
    when(() => bloc.state).thenReturn(done);
    states.add(done);
    await tester.pump();

    await tester.pump();
    expect(handler.sent, [
      isA<AccountDeletionRequestedCommand>().having(
        (command) => command.dueOn,
        'dueOn',
        DateTime(2026, 12, 21),
      ),
    ]);
  });

  testWidgets('a failed request says why and the screen stays', (tester) async {
    await pump(tester, loaded);

    states.add(loaded.copyWith(deleteButton: ButtonStatus.loading));
    await tester.pump();
    final failed = loaded.copyWith(
      status: const StateStatus.error(NoConnectionFailure(source: 't')),
    );
    when(() => bloc.state).thenReturn(failed);
    states.add(failed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(handler.sent, isEmpty);
    expect(find.text('Delete your account?'), findsOneWidget);
  });

  testWidgets('offline preview offers Retry', (tester) async {
    await pump(
      tester,
      const DeleteAccountState(
        reason: DeletionReason.userRequest,
        status: StateStatus.error(NoConnectionFailure(source: 't')),
      ),
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DeleteAccountEvent.retried(),
    );
  });

  testWidgets('a retry keeps the error on screen with Retry loading', (
    tester,
  ) async {
    await pump(
      tester,
      const DeleteAccountState(
        reason: DeletionReason.userRequest,
        status: StateStatus.error(NoConnectionFailure(source: 't')),
        retryButton: ButtonStatus.loading,
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.primaryActionLoading, isTrue);
  });

  testWidgets('ru and kk are complete', (tester) async {
    for (final (locale, title) in [
      ('ru', 'Удаление аккаунта'),
      ('kk', 'Аккаунтты жою'),
    ]) {
      await pump(tester, loaded, locale: locale);
      expect(find.text(title), findsWidgets);
    }
  });

  group('accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester, loaded);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester, loaded, size: const Size(360, 800));

      expect(tester.takeException(), isNull);
    });
  });
}
