import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a themed app of [width] × 800 whose page shows an `open` button;
/// a tap calls [open] with the button's context (the anchor).
Future<void> pumpOverlayHost(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  double width = 390,
  double textScale = 1,
  bool reducedMotion = false,
  TextDirection textDirection = TextDirection.ltr,
  Alignment anchorAlignment = Alignment.center,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, app) => Directionality(
        textDirection: textDirection,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducedMotion,
          ),
          child: app ?? const SizedBox.shrink(),
        ),
      ),
      home: Scaffold(
        body: Align(
          alignment: anchorAlignment,
          child: Builder(
            // Not a Material button: its ink sparkle shader is not bundled
            // when the tests start from the workspace root.
            builder: (context) => GestureDetector(
              onTap: () => open(context),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Taps `open` and lets the overlay finish its enter animation.
Future<void> openOverlay(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Pumps [child] inline (no route) in a themed app of [width] × 800.
Future<void> pumpPanel(
  WidgetTester tester,
  Widget child, {
  double width = 440,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      locale: const Locale('en'),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
