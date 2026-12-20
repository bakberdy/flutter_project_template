import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_otp_cell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  final cells = find.byType(DsOtpCell);
  List<String> digits(WidgetTester tester) => [
    for (final cell in tester.widgetList<DsOtpCell>(cells)) cell.digit,
  ];

  group('DsOtpInput', () {
    testWidgets('cells share the width with gap 12 and are 64 tall', (
      tester,
    ) async {
      await pumpField(
        tester,
        const DsOtpInput(length: 4, label: 'Code'),
        width: 320,
      );
      expect(cells, findsNWidgets(4));
      final first = tester.getRect(cells.at(0));
      final second = tester.getRect(cells.at(1));
      expect(first.height, 64);
      expect(second.left - first.right, 12);
      expect(first.width, (320 - 3 * 12) / 4);
      expect(tester.getRect(cells.at(3)).right, 320);
    });

    testWidgets('cells fill in order; onCompleted only at full length', (
      tester,
    ) async {
      final completed = <String>[];
      final changes = <String>[];
      await pumpField(
        tester,
        DsOtpInput(
          length: 4,
          onChanged: changes.add,
          onCompleted: completed.add,
        ),
      );
      await tester.enterText(find.byType(EditableText), '0');
      await tester.enterText(find.byType(EditableText), '01');
      await tester.enterText(find.byType(EditableText), '012');
      await tester.pump();
      expect(digits(tester), ['0', '1', '2', '']);
      expect(completed, isEmpty);

      await tester.enterText(find.byType(EditableText), '0123');
      await tester.pump();
      expect(digits(tester), ['0', '1', '2', '3']);
      expect(completed, ['0123']);
      expect(changes, ['0', '01', '012', '0123']);
    });

    testWidgets('paste fills all; extra and non-digit characters ignored', (
      tester,
    ) async {
      final completed = <String>[];
      await pumpField(tester, DsOtpInput(onCompleted: completed.add));
      await tester.enterText(find.byType(EditableText), '12-34 56789');
      await tester.pump();
      expect(digits(tester), ['1', '2', '3', '4', '5', '6']);
      expect(completed, ['123456']);
    });

    testWidgets('backspace runs back across cells', (tester) async {
      final controller = TextEditingController(text: '1234');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsOtpInput(controller: controller, length: 4),
      );
      await tester.enterText(find.byType(EditableText), '12');
      await tester.pump();
      expect(digits(tester), ['1', '2', '', '']);
    });

    testWidgets('one-time-code autofill, numeric keyboard, focus ring', (
      tester,
    ) async {
      await pumpField(tester, const DsOtpInput(label: 'Code'));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofillHints, [AutofillHints.oneTimeCode]);
      expect(field.keyboardType, TextInputType.number);

      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), '12');
      await tester.pump();
      final focused = [
        for (final cell in tester.widgetList<DsOtpCell>(cells)) cell.focused,
      ];
      expect(focused, [false, false, true, false, false, false]);
      expect(inputSemantics(tester).label, contains('Code'));
    });

    testWidgets('error keeps the code, rings the cells and is announced', (
      tester,
    ) async {
      final controller = TextEditingController(text: '123456');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsOtpInput(
          controller: controller,
          helperText: 'Enter the code',
          errorText: 'Wrong code',
        ),
      );
      expect(controller.text, '123456');
      expect(find.text('Enter the code'), findsNothing);
      expect(find.text('Wrong code'), findsOneWidget);
      expect(
        tester.widgetList<DsOtpCell>(cells).every((cell) => cell.error),
        isTrue,
      );
      expect(inputSemantics(tester).hint, 'Wrong code');
    });

    testWidgets('loading blocks input and shows a spinner', (tester) async {
      final controller = TextEditingController(text: '1234');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsOtpInput(controller: controller, length: 4, loading: true),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('submit fires only for a full code', (tester) async {
      final submitted = <String>[];
      await pumpField(
        tester,
        DsOtpInput(length: 4, onSubmitted: submitted.add),
      );
      await tester.enterText(find.byType(EditableText), '12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.enterText(find.byType(EditableText), '1234');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, ['1234']);
    });

    testWidgets('Done always: an incomplete code keeps the keyboard; '
        'without onSubmitted Done submits through onCompleted', (
      tester,
    ) async {
      final completed = <String>[];
      await pumpField(
        tester,
        DsOtpInput(length: 4, autofocus: true, onCompleted: completed.add),
      );
      final input = tester.widget<TextField>(find.byType(TextField));
      expect(input.textInputAction, TextInputAction.done);

      await tester.enterText(find.byType(EditableText), '12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(input.focusNode?.hasFocus, isTrue);
      expect(completed, isEmpty);

      await tester.enterText(find.byType(EditableText), '1234');
      expect(completed, ['1234']);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(completed, ['1234', '1234']);
    });
    testWidgets('text set in code is cut to digits and the length', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpField(tester, DsOtpInput(controller: controller));
      controller.text = '12ab3456789';
      await tester.pump();
      expect(controller.text, '123456');
      expect(digits(tester), ['1', '2', '3', '4', '5', '6']);
    });

    testWidgets('the hidden caret stays at the end', (tester) async {
      final controller = TextEditingController(text: '123');
      addTearDown(controller.dispose);
      await pumpField(tester, DsOtpInput(controller: controller));
      await tester.pump();
      controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      expect(controller.selection, const TextSelection.collapsed(offset: 3));
    });

    testWidgets('a shorter length trims the code', (tester) async {
      final controller = TextEditingController(text: '123456');
      addTearDown(controller.dispose);
      await pumpField(tester, DsOtpInput(controller: controller));
      await pumpField(
        tester,
        DsOtpInput(controller: controller, length: 4),
      );
      await tester.pump();
      expect(controller.text, '1234');
      expect(digits(tester), ['1', '2', '3', '4']);
    });

    testWidgets('a new focus node replaces the listener of the old one', (
      tester,
    ) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await pumpField(tester, DsOtpInput(focusNode: first));
      await pumpField(
        tester,
        Column(
          children: [
            DsOtpInput(focusNode: second),
            TextField(focusNode: first),
          ],
        ),
      );
      second.requestFocus();
      await tester.pump();
      expect(
        tester.widgetList<DsOtpCell>(cells).first.focused,
        isTrue,
      );
      // With the OTP input gone, focusing the old node must not reach it.
      await pumpField(tester, TextField(focusNode: first));
      first.requestFocus();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the loading spinner is announced', (tester) async {
      await pumpField(tester, const DsOtpInput(loading: true));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    });

    testWidgets('an error is a live region', (tester) async {
      await pumpField(tester, const DsOtpInput(errorText: 'Wrong code'));
      final data = tester
          .getSemantics(find.text('Wrong code'))
          .getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, isTrue);
    });
  });

  group('DsOtpResend', () {
    Future<int Function()> pumpResend(
      WidgetTester tester,
      DsOtpResendStatus status,
    ) async {
      var taps = 0;
      await pumpField(
        tester,
        DsOtpResend(
          status: status,
          label: 'Send again',
          cooldownLabel: 'Resend in 00:30',
          errorText: 'Could not send the code.',
          onPressed: () => taps++,
        ),
      );
      return () => taps;
    }

    test('the error status needs a message', () {
      expect(
        () => DsOtpResend(
          status: DsOtpResendStatus.error,
          label: 'Send again',
          cooldownLabel: 'Resend in 00:30',
          onPressed: null,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('cooldown: disabled with the timer label', (tester) async {
      final taps = await pumpResend(tester, DsOtpResendStatus.cooldown);
      expect(find.text('Resend in 00:30'), findsOneWidget);
      await tester.tap(find.byType(DsButton));
      expect(taps(), 0);
    });

    testWidgets('ready: tappable', (tester) async {
      final taps = await pumpResend(tester, DsOtpResendStatus.ready);
      await tester.tap(find.text('Send again'));
      expect(taps(), 1);
      // The button hugs its label at the start of the row.
      expect(tester.getTopLeft(find.byType(DsButton)).dx, 0);
      expect(tester.getSize(find.byType(DsButton)).height, 48);
    });

    testWidgets('sending: spinner, taps ignored', (tester) async {
      final taps = await pumpResend(tester, DsOtpResendStatus.sending);
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).loading,
        isTrue,
      );
      await tester.tap(find.byType(DsButton));
      expect(taps(), 0);
    });

    testWidgets('error: message above with a gap, tappable', (tester) async {
      final taps = await pumpResend(tester, DsOtpResendStatus.error);
      expect(find.text('Could not send the code.'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(DsButton)).dy -
            tester.getBottomLeft(find.text('Could not send the code.')).dy,
        8,
      );
      await tester.tap(find.text('Send again'));
      expect(taps(), 1);
    });
  });
}
