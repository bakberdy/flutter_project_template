import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/ui_desktop.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _types = [
  DsSelectOption(value: 'warn', label: 'Warn'),
  DsSelectOption(value: 'suspend', label: 'Suspend'),
];

const _rules = [DsSelectOption(value: 'P6', label: 'P6 · Fraud')];

void main() {
  usePackageAssets();

  late TextEditingController reason;
  late TextEditingController days;

  setUp(() {
    reason = TextEditingController();
    days = TextEditingController();
  });

  tearDown(() {
    reason.dispose();
    days.dispose();
  });

  ModerationActionForm<String> form({
    String? type,
    ValueChanged<String?>? onTypeChanged,
    String? ruleError,
    String? reasonError,
    String? errorMessage,
    String? notice,
    ActionFollowUp? followUp,
    ActionFlag? flag,
    bool busy = false,
    bool withDuration = false,
  }) => ModerationActionForm<String>(
    typeLabel: 'Action',
    typeOptions: _types,
    type: type,
    onTypeChanged: onTypeChanged,
    ruleLabel: 'Rule',
    ruleOptions: _rules,
    rule: null,
    onRuleChanged: (_) {},
    ruleError: ruleError,
    reasonLabel: 'Reason',
    reasonController: reason,
    reasonError: reasonError,
    duration: withDuration
        ? ActionTextInput(
            label: 'Days',
            controller: days,
            digitsOnly: true,
          )
        : null,
    followUp: followUp,
    flag: flag,
    notice: notice,
    noticeTitle: notice == null ? null : 'Note',
    errorMessage: errorMessage,
    busy: busy,
  );

  group('ModerationActionForm', () {
    testWidgets('shows the type, rule and reason fields with their errors', (
      tester,
    ) async {
      await pumpProduct(
        tester,
        form(
          type: 'warn',
          ruleError: 'Choose a rule',
          reasonError: 'Write the reason',
        ),
      );
      expect(find.text('Action'), findsWidgets);
      expect(find.text('Rule'), findsWidgets);
      expect(find.text('Reason'), findsWidgets);
      expect(find.text('Choose a rule'), findsOneWidget);
      expect(find.text('Write the reason'), findsOneWidget);
      expect(find.text('Days'), findsNothing);
    });

    testWidgets('a duration field takes digits only', (tester) async {
      await pumpProduct(tester, form(type: 'suspend', withDuration: true));
      expect(find.text('Days'), findsWidgets);
      await tester.enterText(find.byType(DsTextField), '1a2');
      expect(days.text, '12');
    });

    testWidgets('shows the notice and the server error', (tester) async {
      await pumpProduct(
        tester,
        form(
          type: 'warn',
          notice: 'Takes effect after 24 hours',
          errorMessage: 'The action was not applied',
        ),
      );
      expect(find.text('Takes effect after 24 hours'), findsOneWidget);
      expect(find.text('The action was not applied'), findsOneWidget);
    });

    testWidgets('the follow-up checkbox reveals its duration', (tester) async {
      var ticked = false;
      final followDays = TextEditingController();
      addTearDown(followDays.dispose);
      Widget build() => form(
        type: 'warn',
        followUp: ActionFollowUp(
          label: 'Also suspend the owner',
          value: ticked,
          onChanged: (value) => ticked = value,
          duration: ActionTextInput(
            label: 'Suspension days',
            controller: followDays,
            digitsOnly: true,
          ),
        ),
      );
      await pumpProduct(tester, build());
      expect(find.text('Suspension days'), findsNothing);
      ticked = true;
      await pumpProduct(tester, build());
      expect(find.text('Suspension days'), findsWidgets);
    });

    testWidgets('the flag shows a checkbox that reports a tap', (tester) async {
      bool? changed;
      await pumpProduct(
        tester,
        form(
          type: 'suspend',
          flag: ActionFlag(
            label: 'Suspected minor',
            helperText: 'Starts a 7-day age check',
            value: false,
            onChanged: (value) => changed = value,
          ),
        ),
      );
      expect(find.text('Suspected minor'), findsOneWidget);
      expect(find.text('Starts a 7-day age check'), findsOneWidget);
      await tester.tap(find.byType(DsCheckbox));
      expect(changed, isTrue);
    });

    testWidgets('a fixed type is read-only and busy disables the fields', (
      tester,
    ) async {
      await pumpProduct(tester, form(type: 'warn', busy: true));
      final select = tester.widget<DsSelectField<String>>(
        find.byType(DsSelectField<String>).first,
      );
      expect(select.availability, DsFieldAvailability.readOnly);
      final area = tester.widget<DsTextArea>(find.byType(DsTextArea));
      expect(area.availability, DsFieldAvailability.disabled);
    });
  });
}
