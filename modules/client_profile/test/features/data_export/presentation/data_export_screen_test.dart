import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/common/domain/link_not_opened_failure.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart';
import 'package:client_profile/src/features/data_export/presentation/screens/data_export_screen.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/export_fixtures.dart';

class _MockBloc extends Mock implements DataExportBloc {}

void main() {
  usePackageAssets();

  late _MockBloc bloc;

  setUpAll(() {
    registerFallbackValue(const DataExportEvent.started());
  });

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.add(any())).thenReturn(null);
    when(bloc.close).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    DataExportState state, {
    String locale = 'en',
    Size size = const Size(600, 1800),
    DateTime? now,
  }) async {
    when(() => bloc.state).thenReturn(state);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await withClock(
      Clock.fixed(now ?? DateTime.utc(2026, 11, 29, 12)),
      () async {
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
            home: BlocProvider<DataExportBloc>.value(
              value: bloc,
              child: const DataExportScreen(),
            ),
          ),
        );
        await tester.pump();
      },
    );
  }

  DataExportState loaded([DataExport? export]) => DataExportState(
    loadStatus: const StateStatus.success(),
    export: export,
  );

  Finder button(String label) => find.widgetWithText(DsButton, label);

  testWidgets('with no export: explains and offers a request', (tester) async {
    await pump(tester, loaded());

    expect(find.textContaining('prepared as a file'), findsOneWidget);
    await tester.tap(button('Request a copy'));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DataExportEvent.requested(),
    );
  });

  testWidgets('preparing: shows the status and no new request', (
    tester,
  ) async {
    await pump(tester, loaded(exportOf(DataExportStatus.preparing)));

    expect(find.textContaining('Preparing.'), findsOneWidget);
    expect(button('Request a copy'), findsNothing);
    expect(button('Request a new copy'), findsNothing);
    await tester.tap(button('Refresh status'));
    await tester.pump();
    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DataExportEvent.refreshed(),
    );
  });

  testWidgets('ready: Download opens the link', (tester) async {
    await pump(tester, loaded(exportOf(DataExportStatus.ready)));

    expect(find.textContaining('Ready.'), findsOneWidget);
    await tester.tap(button('Download'));
    await tester.pump();

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DataExportEvent.downloadRequested(),
    );
  });

  testWidgets('expired within 24 h: a new request is off and says when', (
    tester,
  ) async {
    await pump(
      tester,
      loaded(
        exportOf(DataExportStatus.expired),
      ).copyWith(requestButton: ButtonStatus.disabled),
    );

    expect(find.textContaining('expired'), findsOneWidget);
    expect(
      tester.widget<DsButton>(button('Request a new copy')).onPressed,
      isNull,
    );
    expect(find.textContaining('request again after'), findsOneWidget);
  });

  testWidgets('expired and 24 h passed: a new request is possible', (
    tester,
  ) async {
    await pump(tester, loaded(exportOf(DataExportStatus.expired)));

    expect(
      tester.widget<DsButton>(button('Request a new copy')).onPressed,
      isNotNull,
    );
    expect(find.textContaining('request again after'), findsNothing);
  });

  testWidgets('buttons are inert while an action runs', (tester) async {
    await pump(
      tester,
      loaded(
        exportOf(DataExportStatus.ready),
      ).copyWith(downloadButton: ButtonStatus.loading),
    );

    expect(tester.widget<DsButton>(button('Download')).onPressed, isNull);
  });

  testWidgets('offline shows the state with Retry', (tester) async {
    await pump(
      tester,
      const DataExportState(
        loadStatus: StateStatus.error(NoConnectionFailure(source: 't')),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      const DataExportEvent.retried(),
    );
  });

  testWidgets('a retry keeps the error on screen with Retry loading', (
    tester,
  ) async {
    await pump(
      tester,
      const DataExportState(
        loadStatus: StateStatus.error(NoConnectionFailure(source: 't')),
        retryButton: ButtonStatus.loading,
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.primaryActionLoading, isTrue);
  });

  testWidgets('a download link that did not open says so', (tester) async {
    final before = loaded(exportOf(DataExportStatus.ready));
    final failed = before.copyWith(
      actionFailure: const LinkNotOpenedFailure(source: 't'),
      failureSerial: 1,
    );
    when(() => bloc.stream).thenAnswer((_) => Stream.value(failed));
    await pump(tester, before);
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text("Couldn't open the download link. Try again."),
      findsOneWidget,
    );
  });

  testWidgets('ru and kk are complete', (tester) async {
    for (final (locale, title) in [
      ('ru', 'Скачать мои данные'),
      ('kk', 'Деректерімді жүктеу'),
    ]) {
      await pump(tester, loaded(), locale: locale);
      expect(find.text(title), findsOneWidget);
    }
  });

  group('accessibility', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester, loaded(exportOf(DataExportStatus.ready)));

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(
        tester,
        loaded(exportOf(DataExportStatus.ready)),
        size: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
