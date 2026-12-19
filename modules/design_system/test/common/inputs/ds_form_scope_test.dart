import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  TextField input(WidgetTester tester, String label) =>
      tester.widget<TextField>(
        find.descendant(
          of: find.widgetWithText(DsTextField, label),
          matching: find.byType(TextField),
        ),
      );

  Future<void> focus(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(DsTextField, label),
        matching: find.byType(TextField),
      ),
    );
    await tester.pump();
  }

  Future<void> pumpForm(
    WidgetTester tester, {
    VoidCallback? onSubmit,
    bool lastEnabled = true,
    TextInputAction? firstAction,
  }) async {
    await pumpField(
      tester,
      DsFormScope(
        onSubmit: onSubmit,
        child: Column(
          children: [
            DsTextField(label: 'First', textInputAction: firstAction),
            DsDateField(
              label: 'Date',
              confirmLabel: 'Done',
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            ),
            const DsTextField(label: 'Middle'),
            DsTextField(
              label: 'Last',
              availability: lastEnabled
                  ? DsFieldAvailability.enabled
                  : DsFieldAvailability.disabled,
            ),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Next on every field but the last one, Done on the last', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(input(tester, 'First').textInputAction, TextInputAction.next);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byType(DsDateField),
              matching: find.byType(TextField),
            ),
          )
          .textInputAction,
      TextInputAction.next,
    );
    expect(input(tester, 'Middle').textInputAction, TextInputAction.next);
    expect(input(tester, 'Last').textInputAction, TextInputAction.done);
  });

  testWidgets('Next moves to the following field; Done submits', (
    tester,
  ) async {
    var submitted = 0;
    await pumpForm(tester, onSubmit: () => submitted++);

    await focus(tester, 'Middle');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(input(tester, 'Last').focusNode?.hasFocus, isTrue);
    expect(submitted, 0);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, 1);
    expect(input(tester, 'Last').focusNode?.hasFocus, isFalse);
  });

  testWidgets('a disabled field is skipped: the one before it is last', (
    tester,
  ) async {
    var submitted = 0;
    await pumpForm(tester, lastEnabled: false, onSubmit: () => submitted++);
    expect(input(tester, 'Middle').textInputAction, TextInputAction.done);

    await focus(tester, 'Middle');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, 1);
  });

  testWidgets('an action set on the field wins', (tester) async {
    await pumpForm(tester, firstAction: TextInputAction.search);
    expect(input(tester, 'First').textInputAction, TextInputAction.search);
  });

  testWidgets('outside a scope the platform default applies', (tester) async {
    await pumpField(tester, const DsTextField(label: 'Alone'));
    expect(input(tester, 'Alone').textInputAction, isNull);
  });

  testWidgets('focusFirstError focuses the first field showing an error', (
    tester,
  ) async {
    final form = GlobalKey<DsFormScopeState>();
    Widget build({required bool errors}) => DsFormScope(
      key: form,
      child: Column(
        children: [
          const DsTextField(label: 'First'),
          DsTextField(label: 'Second', errorText: errors ? 'Wrong' : null),
          DsTextField(label: 'Third', errorText: errors ? 'Wrong' : null),
        ],
      ),
    );
    await pumpField(tester, build(errors: false));
    await tester.pump();
    expect(form.currentState?.focusFirstError(), isFalse);

    await pumpField(tester, build(errors: true));
    await tester.pump();
    expect(form.currentState?.focusFirstError(), isTrue);
    await tester.pump();
    expect(input(tester, 'Second').focusNode?.hasFocus, isTrue);
  });

  testWidgets('the scope is an autofill group', (tester) async {
    await pumpForm(tester);
    expect(
      find.descendant(
        of: find.byType(DsFormScope),
        matching: find.byType(AutofillGroup),
      ),
      findsOneWidget,
    );
  });
}
