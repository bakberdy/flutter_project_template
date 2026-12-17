import 'dart:ui';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inspector/inspector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:talker_flutter/talker_flutter.dart' show TalkerScreen;

void main() {
  setUp(() async {
    await sl.reset();
    sl.registerSingleton<Talker>(Talker());
  });

  tearDown(sl.reset);

  testWidgets('a development release build shows the button, the inspector '
      'and the banner', (tester) async {
    await _pump(tester, environment: ' Development ');

    expect(_talkerButton, findsOneWidget);
    expect(find.byType(Inspector), findsOneWidget);
    expect(_flavorBanner, findsOneWidget);
    expect(_content, findsOneWidget);
  });

  testWidgets('a debug build of any flavor shows them too', (tester) async {
    await _pump(tester, environment: 'production', debugMode: true);

    expect(_talkerButton, findsOneWidget);
    expect(find.byType(Inspector), findsOneWidget);
    expect(_flavorBanner, findsOneWidget);
  });

  testWidgets('a view focused before the first layout does not throw', (
    tester,
  ) async {
    // As on a fresh load: the app has no navigator yet, only the overlay.
    await tester.pumpWidget(
      MaterialApp(
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: SharedLocalizations.supportedLocales,
        builder: (context, child) => DebugOverlay(
          navigatorKey: GlobalKey<NavigatorState>(),
          bannerColor: Colors.blue,
          environment: 'development',
          inspectorEnabled: false,
          // What a page has besides: one more node to order the button by.
          child: const Focus(child: SizedBox()),
        ),
      ),
      phase: EnginePhase.build,
    );

    for (final direction in [
      ViewFocusDirection.forward,
      ViewFocusDirection.backward,
    ]) {
      tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: tester.view.viewId,
          state: ViewFocusState.focused,
          direction: direction,
        ),
      );
    }

    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(_talkerButton, findsOneWidget);
  });

  testWidgets('a production release build shows only the app', (tester) async {
    await _pump(tester, environment: 'production');

    expect(_talkerButton, findsNothing);
    expect(find.byType(Inspector), findsNothing);
    expect(_flavorBanner, findsNothing);
    expect(_content, findsOneWidget);
  });

  testWidgets('the button is absent when its switch is off', (tester) async {
    await _pump(tester, talkerEnabled: false);

    expect(_talkerButton, findsNothing);
    expect(find.byType(Inspector), findsOneWidget);
    expect(_flavorBanner, findsOneWidget);
  });

  testWidgets('the inspector is absent when its switch is off', (tester) async {
    await _pump(tester, inspectorEnabled: false);

    expect(find.byType(Inspector), findsNothing);
    expect(_content, findsOneWidget);
    expect(_talkerButton, findsOneWidget);
    expect(_flavorBanner, findsOneWidget);
  });

  testWidgets('the button opens Talker and stays hidden until it closes', (
    tester,
  ) async {
    final navigatorKey = await _pump(tester);

    await tester.tap(_talkerButton);
    await tester.pumpAndSettle();
    expect(find.byType(TalkerScreen), findsOneWidget);
    expect(_talkerButton, findsNothing);

    navigatorKey.currentState?.pop();
    await tester.pumpAndSettle();
    expect(find.byType(TalkerScreen), findsNothing);
    expect(_content, findsOneWidget);
    expect(_talkerButton, findsOneWidget);
  });

  testWidgets('the app can go away while Talker is open', (tester) async {
    await _pump(tester);
    await tester.tap(_talkerButton);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

final Finder _talkerButton = find.widgetWithText(DsButton, 'Open Talker');
final Finder _flavorBanner = find.byWidgetPredicate(
  (widget) => widget is Banner && widget.color == Colors.blue,
);
final Finder _content = find.text('Content');

/// Pumps the overlay as the apps do, above the navigator, and returns the
/// key of that navigator. By default it is a development release build.
Future<GlobalKey<NavigatorState>> _pump(
  WidgetTester tester, {
  String environment = 'development',
  bool debugMode = false,
  bool talkerEnabled = true,
  bool inspectorEnabled = true,
}) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, child) => DebugOverlay(
        navigatorKey: navigatorKey,
        bannerColor: Colors.blue,
        environment: environment,
        debugMode: debugMode,
        talkerEnabled: talkerEnabled,
        inspectorEnabled: inspectorEnabled,
        child: child ?? const SizedBox(),
      ),
      home: const Scaffold(body: Center(child: Text('Content'))),
    ),
  );
  return navigatorKey;
}
