import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  late List<String> changes;

  setUp(() => changes = []);

  Widget app(String languageCode, {bool offstage = false}) => Localizations(
    locale: Locale(languageCode),
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Offstage(
      offstage: offstage,
      child: InterfaceLanguageListener(
        onChanged: (_, languageCode) => changes.add(languageCode),
        child: const SizedBox.shrink(),
      ),
    ),
  );

  testWidgets('the language at mount is not a change', (tester) async {
    await tester.pumpWidget(app('en'));
    await tester.pumpWidget(app('en'));

    expect(changes, isEmpty);
  });

  testWidgets('each new language is reported once', (tester) async {
    await tester.pumpWidget(app('en'));
    await tester.pumpWidget(app('ru'));
    await tester.pumpWidget(app('ru'));
    await tester.pumpWidget(app('kk'));

    expect(changes, ['ru', 'kk']);
  });

  testWidgets('a change is reported off screen too', (tester) async {
    await tester.pumpWidget(app('en', offstage: true));
    await tester.pumpWidget(app('ru', offstage: true));

    expect(changes, ['ru']);
  });
}
