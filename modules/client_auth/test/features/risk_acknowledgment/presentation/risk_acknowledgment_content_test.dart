import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_auth/src/features/risk_acknowledgment/presentation/widgets/risk_acknowledgment_content.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support.dart';

/// Words the product never uses (CLAUDE.md rule 4).
final _forbidden = {
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

void main() {
  usePackageAssets();

  Future<void> pump(
    WidgetTester tester, {
    String locale = 'en',
    AcknowledgmentKind kind = AcknowledgmentKind.participant,
    bool checked = false,
    bool submitting = false,
    ValueChanged<bool>? onCheck,
    VoidCallback? onContinue,
    VoidCallback? onDecline,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: Locale(locale),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        ClientAuthLocalizations.delegate,
      ],
      supportedLocales: ClientAuthLocalizations.supportedLocales,
      home: Scaffold(
        // As the screen lays them out: the content, the actions below it.
        body: Column(
          children: [
            Expanded(
              child: RiskAcknowledgmentContent(
                kind: kind,
                documents: staleState.documents,
                checked: checked,
                submitting: submitting,
                onCheckChanged: onCheck ?? (_) {},
              ),
            ),
            RiskAcknowledgmentActions(
              checked: checked,
              submitting: submitting,
              onContinue: onContinue ?? () {},
              onDecline: onDecline ?? () {},
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('shows the text, the links and an unticked box (S6.1, S6.2)', (
    tester,
  ) async {
    await pump(tester);

    expect(find.textContaining('at your own risk'), findsWidgets);
    expect(find.textContaining('The Organizer is responsible'), findsOne);
    expect(find.text('Terms of Service'), findsOne);
    expect(find.text('Community Rules'), findsOne);
    expect(find.text('Organizer Terms'), findsNothing);
    final button = tester.widget<DsButton>(
      find.widgetWithText(DsButton, 'Continue'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Continue works once the box is ticked', (tester) async {
    var continued = 0;
    await pump(tester, checked: true, onContinue: () => continued++);

    await tester.tap(find.widgetWithText(DsButton, 'Continue'));

    expect(continued, 1);
  });

  testWidgets('ticking the box reports the change', (tester) async {
    final changes = <bool>[];
    await pump(tester, onCheck: changes.add);

    await tester.tap(find.byType(DsCheckbox));

    expect(changes, [true]);
  });

  testWidgets('declining reports it and shows no join', (tester) async {
    var declined = 0;
    await pump(tester, onDecline: () => declined++);

    await tester.tap(find.widgetWithText(DsButton, 'Not now'));

    expect(declined, 1);
  });

  testWidgets('submitting shows the loading state and ignores taps', (
    tester,
  ) async {
    var continued = 0;
    await pump(
      tester,
      checked: true,
      submitting: true,
      onContinue: () => continued++,
    );

    final continueButton = find.widgetWithText(DsButton, 'Continue');
    final button = tester.widget<DsButton>(continueButton);
    expect(button.loading, isTrue);
    await tester.tap(continueButton, warnIfMissed: false);
    expect(continued, 0);
  });

  testWidgets('the organizer acknowledgment adds the Organizer Terms', (
    tester,
  ) async {
    await pump(tester, kind: AcknowledgmentKind.organizer);

    expect(find.text('Organizer Terms'), findsOne);
  });

  for (final locale in ['en', 'ru', 'kk']) {
    testWidgets('no forbidden word in $locale (BRQ-01 R14)', (tester) async {
      await pump(tester, locale: locale, kind: AcknowledgmentKind.organizer);

      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data ?? '')
          .join(' ');
      final a = _forbidden[locale];
      expect(a?.hasMatch(texts), isFalse);
    });
  }
}
