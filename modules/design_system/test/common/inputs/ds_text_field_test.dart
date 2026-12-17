import 'dart:ui' show SemanticsValidationResult, Tristate;

import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  const label = 'Name';

  group('variants', () {
    for (final appearance in DsTextFieldAppearance.values) {
      for (final size in DsTextFieldSize.values) {
        testWidgets('${appearance.name} ${size.name} matches Figma', (
          tester,
        ) async {
          await pumpField(
            tester,
            DsTextField(label: label, appearance: appearance, size: size),
          );
          final scheme = schemeIn(tester);
          final filled = appearance == DsTextFieldAppearance.filled;

          // Control height: Medium 48 (as Button/Medium), Compact 40.
          expect(
            tester.getSize(control).height,
            size == DsTextFieldSize.medium ? 48 : 40,
          );
          // Control padding 16 at the sides.
          final input = tester.getTopLeft(find.byType(EditableText));
          expect(input.dx - tester.getTopLeft(control).dx, 16);

          final decoration = controlDecoration(tester);
          final shape = decoration.shape as RoundedRectangleBorder;
          expect(
            shape.borderRadius,
            DsShape.radiusFull,
          );
          expect(
            decoration.color,
            filled ? scheme.surfaceContainerHigh : scheme.surface,
          );
          expect(
            shape.side,
            filled ? BorderSide.none : BorderSide(color: scheme.outline),
          );

          // Label row, gap 8, control, as in Figma.
          final labelBottom = tester.getBottomLeft(find.text(label)).dy;
          expect(tester.getTopLeft(control).dy - labelBottom, 8);
          expect(
            tester.widget<Text>(find.text(label)).style?.fontSize,
            filled ? 16 : 12,
          );
        });
      }
    }
  });

  testWidgets('focus fills Surface and draws the 2 dp Primary ring', (
    tester,
  ) async {
    await pumpField(tester, const DsTextField(label: label));
    final scheme = schemeIn(tester);
    final before = tester.getSize(control);
    expect(focusIndicatorOf(tester), isNull);

    await tester.tap(find.byType(EditableText));
    await tester.pump();

    expect(controlDecoration(tester).color, scheme.surface);
    expect(focusIndicatorOf(tester)?.color, scheme.primary);
    expect(focusIndicatorOf(tester)?.width, 2);
    expect(tester.getSize(control), before);
  });

  group('validation', () {
    testWidgets('error replaces helper, keeps the value, marks invalid', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Baha');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsTextField(
          label: label,
          controller: controller,
          helperText: 'How to address you',
          errorText: 'Check the value',
        ),
      );
      final scheme = schemeIn(tester);

      expect(find.text('How to address you'), findsNothing);
      expect(find.text('Check the value'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Check the value')).style?.color,
        scheme.error,
      );
      expect(controller.text, 'Baha');
      expect(find.text('Baha'), findsOneWidget);

      final side =
          (controlDecoration(tester).shape as RoundedRectangleBorder).side;
      expect(side.color, scheme.error);
      expect(side.width, 2);

      final semantics = inputSemantics(tester);
      expect(semantics.validationResult, SemanticsValidationResult.invalid);
      expect(semantics.label, contains(label));
      expect(semantics.hint, 'Check the value');

      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(focusIndicatorOf(tester)?.color, scheme.error);
    });

    testWidgets('success shows the check and the message in neutral roles', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsTextField(
          label: label,
          appearance: DsTextFieldAppearance.outlined,
          successText: 'Looks good',
        ),
      );
      final scheme = schemeIn(tester);
      expect(find.byWidgetPredicate(isCheck), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Looks good')).style?.color,
        scheme.onSurfaceVariant,
      );
      expect(
        inputSemantics(tester).validationResult,
        SemanticsValidationResult.none,
      );
    });
  });

  group('availability', () {
    testWidgets('disabled: no focus, no clear, no hover', (tester) async {
      final controller = TextEditingController(text: 'Baha');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsTextField(
          label: label,
          controller: controller,
          showClearButton: true,
          availability: DsFieldAvailability.disabled,
        ),
      );
      expect(find.byType(DsIconButton), findsNothing);
      await tester.tap(control);
      await tester.pump();
      expect(focusIndicatorOf(tester), isNull);
      expect(
        tester.widget<TextField>(find.byType(TextField)).enabled,
        isFalse,
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(control));
      await tester.pump();
      expect(hoverColorOf(tester), isNull);
    });

    testWidgets('read-only: focusable, no clear, Surface Container Low', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Baha');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsTextField(
          label: label,
          controller: controller,
          showClearButton: true,
          availability: DsFieldAvailability.readOnly,
        ),
      );
      final scheme = schemeIn(tester);
      expect(find.byType(DsIconButton), findsNothing);
      expect(controlDecoration(tester).color, scheme.surfaceContainerLow);
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(focusIndicatorOf(tester)?.color, scheme.primary);
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    });

    testWidgets('hover shows the On Surface state layer when enabled', (
      tester,
    ) async {
      await pumpField(tester, const DsTextField(label: label));
      final scheme = schemeIn(tester);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(control));
      await tester.pump();
      expect(
        hoverColorOf(tester),
        scheme.onSurface.withValues(alpha: DsState.hover),
      );
    });
  });

  group('accessories', () {
    testWidgets('leading and trailing icons show', (tester) async {
      await pumpField(
        tester,
        const DsTextField(
          label: label,
          leadingIcon: DsIcons.search,
          trailingIcon: DsIcons.info,
        ),
      );
      expect(find.byType(DsIcon), findsNWidgets(2));
    });

    testWidgets('clear empties the text and keeps the focus', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final changes = <String>[];
      await pumpField(
        tester,
        DsTextField(
          label: label,
          controller: controller,
          showClearButton: true,
          onChanged: changes.add,
        ),
      );
      expect(find.byType(DsIconButton), findsNothing);

      await tester.enterText(find.byType(EditableText), 'Baha');
      await tester.pump();
      expect(find.byType(DsIconButton), findsOneWidget);
      // Clear is 48 × 48 and the Medium control stays 48.
      expect(tester.getSize(find.byType(DsIconButton)), const Size(48, 48));
      expect(tester.getSize(control).height, 48);

      await tester.tap(find.byType(DsIconButton));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changes.last, isEmpty);
      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
        isTrue,
      );
      expect(find.byType(DsIconButton), findsNothing);
    });

    testWidgets('counter follows the text', (tester) async {
      await pumpField(
        tester,
        const DsTextField(label: label, showCounter: true, maxLength: 100),
      );
      expect(find.text('0 / 100'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Baha');
      await tester.pump();
      expect(find.text('4 / 100'), findsOneWidget);
    });

    testWidgets('validating shows an announced spinner', (tester) async {
      await pumpField(
        tester,
        const DsTextField(label: label, validating: true),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    });

    testWidgets('the counter is its own semantics node', (tester) async {
      await pumpField(
        tester,
        const DsTextField(label: label, showCounter: true, maxLength: 100),
      );
      expect(find.bySemanticsLabel('0 / 100'), findsOneWidget);
    });

    testWidgets('an error is announced as a live region', (tester) async {
      await pumpField(
        tester,
        const DsTextField(
          label: label,
          helperText: 'Helper',
          errorText: 'Check the value',
        ),
      );
      final data = tester
          .getSemantics(find.text('Check the value'))
          .getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
      expect(data.label, 'Check the value');
    });

    testWidgets('works inside IntrinsicHeight', (tester) async {
      await pumpField(
        tester,
        const IntrinsicHeight(child: DsTextField(label: label)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(control).height, 48);
    });

    testWidgets('required adds the asterisk and required semantics', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsTextField(label: label, required: true),
      );
      final scheme = schemeIn(tester);
      expect(find.text('*'), findsOneWidget);
      expect(tester.widget<Text>(find.text('*')).style?.color, scheme.error);
      expect(
        inputSemantics(tester).flagsCollection.isRequired,
        Tristate.isTrue,
      );
    });
  });
}

bool isCheck(Widget widget) => widget is DsIcon && widget.icon == DsIcons.check;

/// The hover layer color of the only control, or null.
Color? hoverColorOf(WidgetTester tester) {
  final boxes = tester
      .widgetList<DecoratedBox>(
        find.descendant(of: control, matching: find.byType(DecoratedBox)),
      )
      .toList();
  return (boxes[1].decoration as ShapeDecoration).color;
}
