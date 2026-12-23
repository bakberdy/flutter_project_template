import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

const _message = 'Не удалось сохранить профиль';

class _Handler with UiFailureHandlerMixin {}

Failure _failure(FailureType? type) => BackendFailure(
  source: 'test',
  message: _message,
  details: type == null ? null : FailureDetails(statusCode: 400, type: type),
);

Future<void> _pumpAndHandle(
  WidgetTester tester,
  FailureType? type, {
  String? message,
}) async {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          // A plain detector: a Material button's ink-sparkle shader is not
          // bundled when the tests run from the workspace root.
          builder: (context) => GestureDetector(
            onTap: () => _Handler().handleFailure(
              _failure(type),
              context,
              message: message,
            ),
            child: const Text('fail'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('fail'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  usePackageAssets();

  testWidgets('the text of the feature replaces the general one', (
    tester,
  ) async {
    await _pumpAndHandle(tester, null, message: 'Feature text');
    expect(find.text('Feature text'), findsOneWidget);
    expect(find.text(_message), findsNothing);
  });

  testWidgets('silent shows nothing', (tester) async {
    await _pumpAndHandle(tester, FailureType.silent);
    expect(find.text(_message), findsNothing);
  });

  for (final type in [null, FailureType.snackbar, FailureType.inline]) {
    testWidgets('$type shows an error snackbar with the message', (
      tester,
    ) async {
      await _pumpAndHandle(tester, type);
      expect(find.text(_message), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsSnackbarTone.error.icon,
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('alert opens a design-system alert that OK closes', (
    tester,
  ) async {
    await _pumpAndHandle(tester, FailureType.alert);
    await tester.pumpAndSettle();
    final sheet = find.byType(DsBottomSheet<void>);
    expect(sheet, findsOneWidget);
    // A fixed title; the server message is the description.
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text(_message), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  testWidgets('banner shows an error DsBanner that closes', (tester) async {
    await _pumpAndHandle(tester, FailureType.banner);
    await tester.pumpAndSettle();
    final banner = tester.widget<DsBanner>(find.byType(DsBanner));
    expect(banner.title, _message);
    expect(banner.tone, DsBannerTone.error);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(DsBanner), findsNothing);
  });

  testWidgets('banner without a ScaffoldMessenger falls back to an alert', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = DsTheme.light();
    // A WidgetsApp: unlike MaterialApp it adds no ScaffoldMessenger.
    await tester.pumpWidget(
      WidgetsApp(
        color: theme.colorScheme.surface,
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: SharedLocalizations.supportedLocales,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Theme(
          data: theme,
          child: Material(
            child: Builder(
              builder: (context) => Center(
                child: GestureDetector(onTap: () {}, child: const Text('fail')),
              ),
            ),
          ),
        ),
      ),
    );
    // Debug builds stop at the assert; release builds show the alert.
    await expectLater(
      _Handler().handleFailure(
        _failure(FailureType.banner),
        tester.element(find.text('fail')),
      ),
      throwsAssertionError,
    );
  });

  testWidgets('fullScreen shows an error answer page that closes', (
    tester,
  ) async {
    await _pumpAndHandle(tester, FailureType.fullScreen);
    await tester.pumpAndSettle();
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.status, DsAnswerPageStatus.error);
    expect(page.title, 'Something went wrong');
    expect(page.description, _message);
    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.byType(DsAnswerPage), findsNothing);
  });
}
