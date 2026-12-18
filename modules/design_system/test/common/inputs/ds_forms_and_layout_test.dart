import 'dart:ui' show SemanticsValidationResult, Tristate;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  group('DsFormField', () {
    testWidgets('label and asterisk above, message below, 8 apart', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsFormField(
          label: 'Title',
          required: true,
          supportingText: 'A hint',
          control: SizedBox(height: 48),
        ),
      );
      final scheme = schemeIn(tester);
      expect(find.text('*'), findsOneWidget);
      expect(tester.widget<Text>(find.text('*')).style?.color, scheme.error);
      final control = find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == 48,
      );
      expect(
        tester.getTopLeft(control).dy -
            tester.getBottomLeft(find.text('Title')).dy,
        8,
      );
      expect(
        tester.getTopLeft(find.text('A hint')).dy -
            tester.getBottomLeft(control).dy,
        8,
      );
    });

    testWidgets('error replaces the message and marks invalid', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsFormField(
          label: 'Title',
          supportingText: 'A hint',
          errorText: 'Check the value',
          control: SizedBox(height: 48),
        ),
      );
      expect(find.text('A hint'), findsNothing);
      expect(
        tester.widget<Text>(find.text('Check the value')).style?.color,
        schemeIn(tester).error,
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Title'))
          .getSemanticsData();
      expect(data.validationResult, SemanticsValidationResult.invalid);
      expect(data.hint, 'Check the value');
    });

    testWidgets('announces the label once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpField(
        tester,
        const DsFormField(
          label: 'Title',
          supportingText: 'A hint',
          control: SizedBox(height: 48),
        ),
      );

      expect(find.bySemanticsLabel('Title'), findsOneWidget);
      expect(find.bySemanticsLabel('A hint'), findsNothing);
      handle.dispose();
    });
  });

  group('DsFormGroup', () {
    testWidgets('error under the title, fields 16 apart', (tester) async {
      await pumpField(
        tester,
        const DsFormGroup(
          title: 'Form data',
          description: 'Fill in the required fields.',
          errorText: 'Fix the errors first.',
          children: [
            DsTextField(label: 'First'),
            DsTextField(label: 'Second'),
          ],
        ),
      );
      final error = tester.getRect(find.text('Fix the errors first.'));
      expect(
        error.top,
        greaterThan(tester.getRect(find.text('Form data')).bottom),
      );
      expect(error.bottom, lessThan(tester.getRect(find.text('First')).top));
      final fields = find.byType(DsTextField);
      expect(
        tester.getTopLeft(fields.at(1)).dy -
            tester.getBottomLeft(fields.at(0)).dy,
        16,
      );
    });

    testWidgets('disabled dims the group and blocks input', (tester) async {
      await pumpField(
        tester,
        const DsFormGroup(
          title: 'Form data',
          enabled: false,
          children: [DsTextField(label: 'First')],
        ),
      );
      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        DsState.disabledContent,
      );
      await tester.tap(find.byType(EditableText), warnIfMissed: false);
      await tester.pump();
      expect(focusIndicatorOf(tester), isNull);
      final data = tester
          .getSemantics(
            find
                .descendant(
                  of: find.byType(DsFormGroup),
                  matching: find.byType(Column),
                )
                .first,
          )
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
    });
  });

  group('layout', () {
    List<(String, Widget)> fields(String text) => [
      (
        'TextField',
        DsTextField(
          label: text,
          helperText: text,
          leadingIcon: DsIcons.search,
          showCounter: true,
          maxLength: 100,
          required: true,
        ),
      ),
      ('PasswordField', DsPasswordField(label: text, helperText: text)),
      (
        'NumberField',
        DsNumberField(
          label: text,
          value: 4,
          helperText: text,
          onChanged: (_) {},
        ),
      ),
      ('TextArea', DsTextArea(label: text, helperText: text, maxLength: 9)),
      (
        'PhoneField',
        DsPhoneField(
          label: text,
          helperText: text,
          onCountryPressed: () {},
        ),
      ),
      ('OtpInput', DsOtpInput(label: text, helperText: text)),
      (
        'OtpResend',
        DsOtpResend(
          status: DsOtpResendStatus.error,
          label: text,
          cooldownLabel: text,
          errorText: text,
          onPressed: () {},
        ),
      ),
      (
        'CountryList',
        DsCountryList(
          selected: DsCountry.kazakhstan,
          onSelected: (_) {},
        ),
      ),
      (
        'FormField',
        DsFormField(
          label: text,
          supportingText: text,
          control: DsTextField(label: text),
        ),
      ),
      (
        'FormGroup',
        DsFormGroup(
          title: text,
          description: text,
          errorText: text,
          children: [DsTextField(label: text)],
        ),
      ),
    ];

    for (final (width, scale) in [(320.0, 1.0), (1440.0, 1.0), (320.0, 2.0)]) {
      for (final (name, _) in fields('x')) {
        testWidgets('$name at $width, text scale $scale: no overflow', (
          tester,
        ) async {
          final widget = fields(longLabel)
              .firstWhere((field) => field.$1 == name)
              .$2;
          await pumpField(tester, widget, width: width, textScale: scale);
          expect(tester.takeException(), isNull);
          final size = tester.getSize(
            find
                .descendant(
                  of: find.byWidget(widget),
                  matching: find.byType(Column),
                )
                .first,
          );
          if (name != 'OtpResend' &&
              name != 'CountryList' &&
              name != 'FormGroup') {
            // Fill to the parent within the minimum and maximum field width.
            expect(size.width, width.clamp(280, 840));
          }
        });
      }
    }

    testWidgets('control height grows above the minimum at large text scale', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsTextField(
          label: 'Name',
          size: DsTextFieldSize.compact,
          placeholder: 'Your name',
        ),
        width: 320,
        textScale: 3,
      );
      expect(tester.getSize(control).height, greaterThan(48));
      expect(tester.takeException(), isNull);
    });
  });
}
