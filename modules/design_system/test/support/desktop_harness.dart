import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] in a light themed app of [size] (English design-system
/// strings) with the given [direction] and [textScale]. With [align] the
/// child sits at the top start of the body (loose constraints); otherwise
/// it gets the whole body.
Future<void> pumpDesktop(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1440, 900),
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool align = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: align
                ? Align(alignment: AlignmentDirectional.topStart, child: child)
                : child,
          ),
        ),
      ),
    ),
  );
}

/// Presses [key] with keyboard highlight mode on.
Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// The non-empty semantics labels of the screen in traversal order.
List<String> semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void collect(SemanticsNode node) {
    final label = node.getSemanticsData().label;
    if (label.isNotEmpty) labels.add(label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(collect);
  }

  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) collect(root);
  return labels;
}
