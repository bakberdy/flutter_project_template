import 'dart:convert';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A 1 × 1 PNG: a photo that always decodes.
final MemoryImage testPhoto = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
    '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
);

/// Bytes no codec decodes: a photo that fails.
final MemoryImage brokenPhoto = MemoryImage(
  Uint8List.fromList(const [0, 1, 2, 3]),
);

/// The stage a product golden captures.
const Key productStage = ValueKey('product stage');

/// Pumps [child] at the top-start of a themed app: [width] wide (null: no
/// width bound) inside a 16 padding on `Surface`, in [locale] (Russian, the
/// Figma copy, by default), the light or [dark] theme and [textScale].
/// Waits for SVG icons and images, so the result can be matched with
/// [expectProductGolden].
Future<void> pumpProduct(
  WidgetTester tester,
  Widget child, {
  double? width = 408,
  bool dark = false,
  Locale locale = const Locale('ru'),
  double textScale = 1,
  TextDirection? direction,
}) async {
  tester.view.physicalSize = Size((width ?? 1200) + 64, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? DsTheme.dark() : DsTheme.light(),
      locale: locale,
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: direction ?? Directionality.of(context),
            child: Material(
              color: context.dsColors.surface,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: RepaintBoundary(
                  key: productStage,
                  child: ColoredBox(
                    color: context.dsColors.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(DsSpacing.spacing16),
                      // No height bound: the stage hugs the component.
                      child: UnconstrainedBox(
                        alignment: AlignmentDirectional.topStart,
                        child: width == null
                            ? child
                            : SizedBox(width: width, child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await settleAssets(tester);
}

/// Lets SVG pictures and images finish loading, which happens outside the
/// fake clock of widget tests.
Future<void> settleAssets(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// Matches the stage of [pumpProduct] with `goldens/[name].png` next to
/// the test.
Future<void> expectProductGolden(WidgetTester tester, String name) =>
    expectLater(
      find.byKey(productStage),
      matchesGoldenFile('goldens/$name.png'),
    );

/// The three golden scenarios of a product component: light and dark at
/// [width] in Russian, and 320 wide with text scale 2.
void productGoldens(
  String name,
  Widget Function() build, {
  double width = 408,
}) {
  group('$name goldens', () {
    testWidgets('light', (tester) async {
      await pumpProduct(tester, build(), width: width);
      await expectProductGolden(tester, '${name}_light');
    });
    testWidgets('dark', (tester) async {
      await pumpProduct(tester, build(), width: width, dark: true);
      await expectProductGolden(tester, '${name}_dark');
    });
    testWidgets('320 wide, text scale 2', (tester) async {
      await pumpProduct(tester, build(), width: 320, textScale: 2);
      await expectProductGolden(tester, '${name}_320_text2');
    });
  });
}
