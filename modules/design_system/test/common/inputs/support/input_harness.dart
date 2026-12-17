import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

export '../../actions/support/action_harness.dart' show longLabel, pumpAction;

/// Pumps [child] at the top of a [width]-wide themed app, stretched to the
/// width the way a form column lays out its fields.
Future<void> pumpField(
  WidgetTester tester,
  Widget child, {
  double width = 440,
  double textScale = 1,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Material(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child],
          ),
        ),
      ),
    ),
  );
}

/// The `Control` frame of the only field.
final Finder control = find.byType(DsFieldControl);

/// The fill and stroke of the only control.
ShapeDecoration controlDecoration(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: control, matching: find.byType(DecoratedBox)).first,
  );
  return box.decoration as ShapeDecoration;
}

/// The focus indicator stroke of the only control, or null when hidden.
BorderSide? focusIndicatorOf(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: control, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (box.position == DecorationPosition.foreground &&
        decoration is ShapeDecoration) {
      return (decoration.shape as RoundedRectangleBorder).side;
    }
  }
  return null;
}

/// The color scheme of the pumped app.
ColorScheme schemeIn(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

/// The semantics data of the editable text of the only field.
SemanticsData inputSemantics(WidgetTester tester, [Finder? editable]) => tester
    .getSemantics(editable ?? find.byType(EditableText))
    .getSemanticsData();
