import 'package:design_system/design_system.dart';
import 'package:design_system/src/common/inputs/internal/ds_phone_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';
import 'support/input_harness.dart';

void main() {
  usePackageAssets();

  group('DsCountry', () {
    test('four countries; the fallback is the United States', () {
      expect(DsCountry.values.map((country) => country.isoCode), [
        'KZ',
        'RU',
        'US',
        'GB',
      ]);
      expect(DsCountry.fallback, DsCountry.unitedStates);
      expect(DsCountry.forRegion('KZ'), DsCountry.kazakhstan);
      expect(DsCountry.forRegion('gb'), DsCountry.unitedKingdom);
      expect(DsCountry.forRegion('FR'), DsCountry.fallback);
      expect(DsCountry.forRegion(null), DsCountry.fallback);
      expect(DsCountry.formatE164('+12025550143'), '+1 202 555 0143');
      expect(DsCountry.formatE164('+77771234567'), '+7 777 123 45 67');
      expect(DsCountry.formatE164('+442071234567'), '+44 2071 234567');
      expect(DsCountry.formatE164('+330123456789'), '+330123456789');
      expect(DsCountry.fromIsoCode('ru'), DsCountry.russia);
      expect(DsCountry.fromDialCode('+7'), DsCountry.kazakhstan);
      expect(DsCountry.fromDialCode('+44'), DsCountry.unitedKingdom);
    });

    test('normalizes typed and pasted numbers to E.164', () {
      const kz = DsCountry.kazakhstan;
      for (final input in [
        '87771234567',
        '+7 777 123 45 67',
        '+77771234567',
        '777 123 45 67',
        '(777) 123-45-67',
      ]) {
        expect(kz.toE164(input), '+77771234567', reason: input);
      }
      expect(kz.formatNational('7771234567'), '777 123 45 67');
      expect(kz.formatNational('77712'), '777 12');
      expect(kz.nationalOf('+77771234567'), '7771234567');
      expect(kz.isComplete('+77771234567'), isTrue);
      expect(kz.isComplete('+7777123'), isFalse);
      expect(kz.toE164(''), '');
      expect(
        DsCountry.unitedKingdom.toE164('07700 900123'),
        '+447700900123',
      );
      expect(
        DsCountry.unitedStates.toE164('+1 555 010 0199'),
        '+15550100199',
      );
    });
  });

  group('DsPhoneField', () {
    /// Types [keys] one at a time and returns every reported value.
    Future<List<String>> typeKeys(WidgetTester tester, String keys) async {
      final values = <String>[];
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          onChanged: values.add,
        ),
      );
      for (final key in keys.split('')) {
        final current = tester.widget<TextField>(find.byType(TextField));
        await tester.enterText(
          find.byType(EditableText),
          '${current.controller?.text ?? ''}$key',
        );
        await tester.pump();
      }
      return values;
    }

    void expectCompleteOnlyAtEnd(List<String> values, String last) {
      const kz = DsCountry.kazakhstan;
      expect(values.last, last);
      for (final value in values.take(values.length - 1)) {
        expect(kz.isComplete(value), isFalse, reason: value);
      }
      expect(kz.isComplete(values.last), isTrue);
    }

    for (final (keys, shown) in [
      ('87771234567', '8 777 123 45 67'),
      ('+7 777 123 45 67', '+7 777 123 45 67'),
      ('7 777 123 45 67', '7 777 123 45 67'),
      ('7771234567', '777 123 45 67'),
    ]) {
      testWidgets('typing «$keys» key by key ends at +77771234567', (
        tester,
      ) async {
        final values = await typeKeys(tester, keys);
        expectCompleteOnlyAtEnd(values, '+77771234567');
        expect(find.text(shown), findsOneWidget);
      });
    }

    testWidgets('8777123456 is the incomplete 777 123 456', (tester) async {
      final values = await typeKeys(tester, '8777123456');
      expect(values.last, '+7777123456');
      expect(DsCountry.kazakhstan.isComplete(values.last), isFalse);
    });

    testWidgets('a full number after the trunk 8 keeps every digit', (
      tester,
    ) async {
      final values = await typeKeys(tester, '877712345679');
      expect(values.last, '+77771234567');
      expect(find.text('8 777 123 45 67'), findsOneWidget);
    });

    testWidgets('paste of +7 777 123 45 67 is normalized', (tester) async {
      final values = <String>[];
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          onChanged: values.add,
        ),
      );
      await tester.enterText(find.byType(EditableText), '+7 777 123 45 67');
      await tester.pump();
      expect(values.last, '+77771234567');
      expect(find.text('+7 777 123 45 67'), findsOneWidget);
    });

    testWidgets('a digit after a full number is ignored', (tester) async {
      final controller = TextEditingController(text: '777 123 45 67');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          controller: controller,
        ),
      );
      await tester.enterText(find.byType(EditableText), '777 123 45 678');
      await tester.pump();
      expect(controller.text, '777 123 45 67');
    });

    testWidgets('digits stay left to right in an RTL app', (tester) async {
      await pumpField(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: DsPhoneField(country: DsCountry.kazakhstan, label: 'Phone'),
        ),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).textDirection,
        TextDirection.ltr,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).keyboardType,
        TextInputType.phone,
      );
    });

    for (final (action, type) in [
      // The phone pad of iOS has no action key: Done and Next take the
      // number keyboard that has one; a new line keeps the pad.
      (
        TextInputAction.done,
        const TextInputType.numberWithOptions(signed: true),
      ),
      (
        TextInputAction.next,
        const TextInputType.numberWithOptions(signed: true),
      ),
      (TextInputAction.newline, TextInputType.phone),
    ]) {
      testWidgets('on iOS ${action.name} uses $type', (tester) async {
        await pumpField(
          tester,
          DsPhoneField(
            country: DsCountry.kazakhstan,
            label: 'Phone',
            textInputAction: action,
          ),
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).keyboardType,
          type,
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }

    testWidgets('wrong length shows the caller error and keeps the value', (
      tester,
    ) async {
      final controller = TextEditingController(text: '777 12');
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsPhoneField(
          label: 'Phone',
          controller: controller,
          errorText: 'Check the number',
        ),
      );
      expect(find.text('Check the number'), findsOneWidget);
      expect(controller.text, '777 12');
    });

    testWidgets('country button calls back and is named «Country code»', (
      tester,
    ) async {
      var taps = 0;
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          onCountryPressed: () => taps++,
        ),
      );
      await tester.tap(find.bySemanticsLabel('Country code'));
      expect(taps, 1);
      expect(find.text('+7'), findsOneWidget);
      expect(find.byWidgetPredicate(isChevron), findsOneWidget);
    });

    testWidgets('read-only hides the chevron and ignores the button', (
      tester,
    ) async {
      var taps = 0;
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          availability: DsFieldAvailability.readOnly,
          onCountryPressed: () => taps++,
        ),
      );
      expect(find.byWidgetPredicate(isChevron), findsNothing);
      await tester.tap(find.text('+7'));
      expect(taps, 0);
    });

    testWidgets('picking Russia shows its flag and +7 and reports RU', (
      tester,
    ) async {
      DsCountry? reported;
      await pumpField(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            final country = reported ?? DsCountry.kazakhstan;
            return Column(
              children: [
                DsPhoneField(
                  label: 'Phone',
                  country: country,
                  onCountryPressed: () {},
                ),
                DsCountryList(
                  selected: country,
                  onSelected: (value) => setState(() => reported = value),
                ),
              ],
            );
          },
        ),
      );
      expect(find.text('Russia'), findsOneWidget);
      expect(find.text('Kazakhstan'), findsOneWidget);

      await tester.tap(find.text('Russia'));
      await tester.pump();

      expect(reported?.isoCode, 'RU');
      final field = find.byType(DsPhoneField);
      expect(tester.widget<DsPhoneField>(field).country.isoCode, 'RU');
      expect(
        find.descendant(of: field, matching: find.text('+7')),
        findsOneWidget,
      );
      final flag = tester.widget<Image>(
        find.descendant(of: field, matching: find.byType(Image)),
      );
      expect(
        (flag.image as AssetImage).assetName,
        DsCountry.russia.flag.path,
      );
      // The list marks Russia selected.
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Russia +7'))
            .getSemanticsData()
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
    });

    testWidgets('changing the country re-masks and reports the value', (
      tester,
    ) async {
      final controller = TextEditingController(text: '777 123 45 67');
      addTearDown(controller.dispose);
      final values = <String>[];
      await pumpField(
        tester,
        DsPhoneField(
          label: 'Phone',
          controller: controller,
          onChanged: values.add,
        ),
      );
      await pumpField(
        tester,
        DsPhoneField(
          label: 'Phone',
          controller: controller,
          country: DsCountry.unitedKingdom,
          onChanged: values.add,
        ),
      );
      await tester.pump();
      expect(controller.text, '7771 234567');
      expect(values, ['+447771234567']);
    });

    testWidgets('the caret stays among the digits after an edit', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpField(
        tester,
        DsPhoneField(
          country: DsCountry.kazakhstan,
          label: 'Phone',
          controller: controller,
        ),
      );
      await tester.showKeyboard(find.byType(EditableText));
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '777 1923 45 6',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      await tester.pump();
      expect(controller.text, '777 192 34 56');
      expect(controller.selection, const TextSelection.collapsed(offset: 6));
    });
  });

  group('DsPhoneFormatter caret', () {
    final formatter = DsPhoneFormatter(DsCountry.kazakhstan);
    TextEditingValue edit(String old, String text, int caret) =>
        formatter.formatEditUpdate(
          TextEditingValue(
            text: old,
            selection: TextSelection.collapsed(offset: old.length),
          ),
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: caret),
          ),
        );

    test('insert in the middle keeps the caret after the new digit', () {
      final result = edit('777 123 45 6', '777 1923 45 6', 6);
      expect(result.text, '777 192 34 56');
      expect(result.selection.baseOffset, 6);
    });

    test('delete in the middle keeps the caret in place', () {
      final result = edit('777 123 45 67', '777 13 45 67', 5);
      expect(result.text, '777 134 56 7');
      expect(result.selection.baseOffset, 5);
    });

    test('deleting the space after 777 deletes the digit before it', () {
      final result = edit('777 123 45 67', '777123 45 67', 3);
      expect(result.text, '771 234 56 7');
      expect(result.selection.baseOffset, 2);
    });
  });
}

bool isChevron(Widget widget) =>
    widget is DsIcon && widget.icon == DsIcons.expandMore;
