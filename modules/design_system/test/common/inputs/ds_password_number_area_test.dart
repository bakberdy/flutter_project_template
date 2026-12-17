import 'dart:ui' show SemanticsAction;

import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_control.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  group('DsPasswordField', () {
    testWidgets('toggle shows and hides the text, labelled show / hide', (
      tester,
    ) async {
      await pumpField(tester, const DsPasswordField(label: 'Password'));
      TextField field() => tester.widget<TextField>(find.byType(TextField));

      expect(field().obscureText, isTrue);
      expect(field().enableSuggestions, isFalse);
      expect(field().autocorrect, isFalse);
      expect(find.bySemanticsLabel('Show password'), findsOneWidget);
      expect(
        tester.getSize(find.byType(DsToggleIconButton)),
        const Size(48, 48),
      );

      await tester.tap(find.byType(DsToggleIconButton));
      await tester.pump();
      expect(field().obscureText, isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
      expect(
        tester
            .widget<DsToggleIconButton>(
              find.byType(DsToggleIconButton),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('desktop theme: as high as a text field beside it', (
      tester,
    ) async {
      Future<double> heightOf(Widget field) async {
        await pumpField(tester, field);
        return tester.getSize(find.byType(DsFieldControl)).height;
      }

      expect(
        await heightOf(const DsPasswordField(label: 'P')),
        DsSize.textFieldMedium + 2 * DsSpacing.spacing4,
      );
      expect(
        await heightOf(
          const DsDesktopTheme(child: DsPasswordField(label: 'P')),
        ),
        await heightOf(const DsTextField(label: 'E')),
      );
    });

    testWidgets('read-only hides the toggle, disabled disables it', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsPasswordField(
          label: 'Password',
          availability: DsFieldAvailability.readOnly,
        ),
      );
      expect(find.byType(DsToggleIconButton), findsNothing);

      await pumpField(
        tester,
        const DsPasswordField(
          label: 'Password',
          availability: DsFieldAvailability.disabled,
        ),
      );
      expect(
        tester
            .widget<DsToggleIconButton>(find.byType(DsToggleIconButton))
            .onChanged,
        isNull,
      );
    });
  });

  group('DsNumberField', () {
    Future<List<int>> pumpNumber(
      WidgetTester tester, {
      required int value,
      DsFieldAvailability availability = DsFieldAvailability.enabled,
    }) async {
      final changes = <int>[];
      await pumpField(
        tester,
        DsNumberField(
          label: 'Participants',
          value: value,
          min: 2,
          max: 50,
          step: 2,
          helperText: 'From 2 to 50',
          availability: availability,
          onChanged: changes.add,
        ),
      );
      return changes;
    }

    Finder stepper(DsIcons icon) => find.byWidgetPredicate(
      (widget) => widget is DsIconButton && widget.icon == icon,
    );

    DsIconButton button(WidgetTester tester, DsIcons icon) =>
        tester.widget<DsIconButton>(
          find.byWidgetPredicate(
            (widget) => widget is DsIconButton && widget.icon == icon,
          ),
        );

    testWidgets('+ and − change the value by the step', (tester) async {
      final changes = await pumpNumber(tester, value: 4);
      await tester.tap(stepper(DsIcons.add));
      await tester.tap(stepper(DsIcons.remove));
      expect(changes, [6, 2]);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('the button at a limit is disabled', (tester) async {
      await pumpNumber(tester, value: 2);
      expect(button(tester, DsIcons.remove).onPressed, isNull);
      expect(button(tester, DsIcons.add).onPressed, isNotNull);

      await pumpNumber(tester, value: 50);
      expect(button(tester, DsIcons.add).onPressed, isNull);
      expect(button(tester, DsIcons.remove).onPressed, isNotNull);
    });

    testWidgets('read-only disables both buttons', (tester) async {
      await pumpNumber(
        tester,
        value: 4,
        availability: DsFieldAvailability.readOnly,
      );
      expect(button(tester, DsIcons.add).onPressed, isNull);
      expect(button(tester, DsIcons.remove).onPressed, isNull);
    });

    testWidgets('layout: text column + 16 + 48 · 4 · value · 4 · 48', (
      tester,
    ) async {
      await pumpNumber(tester, value: 4);
      final decrement = find.byWidgetPredicate(
        (widget) => widget is DsIconButton && widget.icon == DsIcons.remove,
      );
      final increment = find.byWidgetPredicate(
        (widget) => widget is DsIconButton && widget.icon == DsIcons.add,
      );
      expect(tester.getSize(decrement), const Size(48, 48));
      expect(tester.getTopRight(increment).dx, 440);
      final value = tester.getRect(find.text('4'));
      expect(value.width, greaterThanOrEqualTo(32));
      expect(value.left - tester.getTopRight(decrement).dx, 4);
      expect(tester.getTopLeft(increment).dx - value.right, 4);
      final labelRight = tester.getTopRight(find.text('Participants')).dx;
      expect(
        tester.getTopLeft(decrement).dx - labelRight,
        greaterThanOrEqualTo(16),
      );
    });

    testWidgets('one adjustable semantics node', (tester) async {
      final changes = await pumpNumber(tester, value: 4);
      final node = tester.getSemantics(find.bySemanticsLabel('Participants'));
      final data = node.getSemanticsData();
      expect(data.value, '4');
      expect(data.increasedValue, '6');
      expect(data.decreasedValue, '2');
      tester.semantics.performAction(
        find.semantics.byLabel('Participants'),
        SemanticsAction.increase,
      );
      expect(changes, [6]);
      // The steppers act through this node only.
      expect(find.bySemanticsLabel('Increase'), findsNothing);
      expect(find.bySemanticsLabel('Decrease'), findsNothing);
    });

    test('a value outside min…max is rejected', () {
      expect(
        () => DsNumberField(
          label: 'Participants',
          value: 60,
          max: 50,
          onChanged: null,
        ),
        throwsAssertionError,
      );
    });
  });

  group('DsTextArea', () {
    testWidgets('control grows from 128 and the counter updates', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsTextArea(
          label: 'Description',
          helperText: 'Help them prepare',
          maxLength: 1000,
        ),
      );
      expect(tester.getSize(control).height, 128);
      expect(find.text('0 / 1000'), findsOneWidget);

      final text = List.filled(
        12,
        'A long line of meetup description.',
      ).join('\n');
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump();

      expect(tester.getSize(control).height, greaterThan(128));
      expect(find.text('${text.length} / 1000'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'has the corners of the text field rounded ends, also focused',
      (tester) async {
        RoundedRectangleBorder shape() =>
            controlDecoration(tester).shape as RoundedRectangleBorder;

        await pumpField(tester, const DsTextField(label: 'Title'));
        // The single-line field is a pill: its visual corner is half its
        // height.
        expect(shape().borderRadius, DsShape.radiusFull);
        final expected = BorderRadius.all(
          Radius.circular(tester.getSize(control).height / 2),
        );

        await pumpField(tester, const DsTextArea(label: 'Description'));
        expect(shape().borderRadius, expected);

        await tester.tap(find.byType(EditableText));
        await tester.pump();
        // Fill, hover layer and focus ring share the radius.
        final layers = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: control, matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<ShapeDecoration>()
            .map((decoration) => decoration.shape as RoundedRectangleBorder);
        expect(layers, isNotEmpty);
        expect(
          layers.every((border) => border.borderRadius == expected),
          isTrue,
        );
      },
    );

    testWidgets('error replaces the helper', (tester) async {
      await pumpField(
        tester,
        const DsTextArea(
          label: 'Description',
          helperText: 'Help them prepare',
          errorText: 'At least 20 characters',
        ),
      );
      expect(find.text('Help them prepare'), findsNothing);
      expect(find.text('At least 20 characters'), findsOneWidget);
    });
  });
}
