// Every message of the module that names the app through the {appName}
// placeholder, rendered in en, ru and kk with the name from BrandConfig. The
// name is whatever the brand file passed to the run holds.
import 'package:brand/brand_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/registration_ui_support.dart';

/// `registrationConsentsHeadline`.
const _consentsHeadline = _Texts(
  en: 'Welcome to ${BrandConfig.appName}',
  ru: 'Добро пожаловать в приложение ${BrandConfig.appName}',
  kk: '${BrandConfig.appName} қолданбасына қош келдіңіз',
);

/// A text in the three interface languages.
class _Texts {
  const _Texts({required this.en, required this.ru, required this.kk});

  final String en;
  final String ru;
  final String kk;

  String of(String code) => switch (code) {
    'en' => en,
    'ru' => ru,
    _ => kk,
  };
}

const _locales = [Locale('en'), Locale('ru'), Locale('kk')];

void main() {
  test('the brand file is passed to the run', () {
    expect(BrandConfig.appName, isNotEmpty);
  });

  group('registration, step 1', () {
    for (final locale in _locales) {
      final code = locale.languageCode;

      testWidgets('the headline names the app ($code)', (tester) async {
        await openRegistration(tester, locale: locale);
        expect(find.text(_consentsHeadline.of(code)), findsOneWidget);
      });
    }
  });
}
